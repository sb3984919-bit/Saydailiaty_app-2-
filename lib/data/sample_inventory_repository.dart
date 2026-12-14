import '../core/text_utils.dart';
import '../models/inventory_item.dart';
import '../models/search_result.dart';
import 'inventory_repository.dart';
import 'pharmacy_repository.dart';
import 'sample_pharmacy_repository.dart';

/// بيانات تجريبية في الذاكرة (خيالية). تُستبدل بقاعدة البيانات في خطوة لاحقة.
class SampleInventoryRepository implements InventoryRepository {
  SampleInventoryRepository({PharmacyRepository? pharmacies})
      : _pharmacies = pharmacies ?? SamplePharmacyRepository.shared;

  /// نسخة مشتركة يستعملها التطبيق: ما يحذفه الصيدلي من المخزون يختفي من
  /// نتائج البحث أيضاً.
  static final SampleInventoryRepository shared = SampleInventoryRepository();

  final PharmacyRepository _pharmacies;

  /// قائمة الأصناف (قابلة للتعديل: حذف الآن، وإضافة وتعديل لاحقاً).
  final List<InventoryItem> _items = _seed();

  static final _created = DateTime(2026, 1, 1);

  static InventoryItem _item(String id, String pharmacyId, String scientific,
      String? trade, String form, int qty, double price) {
    return InventoryItem(
      itemId: id,
      pharmacyId: pharmacyId,
      scientificName: scientific,
      searchKey: normalizeKey(scientific),
      tradeName: trade,
      formStrength: form,
      quantity: qty,
      price: price,
      updatedAt: _created,
    );
  }

  static List<InventoryItem> _seed() => [
    // باراسيتامول: 4 صيدليات (كما في تصميم شاشة النتائج)
    _item('i1', 'ph1', 'باراسيتامول', 'بنادول', 'أقراص 500 مجم', 24, 1500),
    _item('i2', 'ph2', 'باراسيتامول', 'بنادول', 'أقراص 500 مجم', 12, 1600),
    _item('i3', 'ph3', 'باراسيتامول', 'كاليبول', 'أقراص 500 مجم', 3, 1450),
    _item('i4', 'ph4', 'باراسيتامول', 'بنادول', 'أقراص 500 مجم', 40, 1550),
    // أصناف أخرى
    _item('i5', 'ph1', 'إيبوبروفين', 'بروفين', 'أقراص 400 مجم', 30, 2000),
    _item('i6', 'ph3', 'إيبوبروفين', 'بروفين', 'أقراص 400 مجم', 8, 2100),
    _item('i7', 'ph2', 'أموكسيسيلين', 'أموكسيل', 'كبسولات 500 مجم', 15, 4500),
    // أصناف إضافية في مخزون صيدلية الشفاء (لتنويع حالات الكمية في شاشة المخزون)
    _item('i10', 'ph1', 'أنسولين', 'لانتوس', '100 وحدة', 3, 9500),
    _item('i11', 'ph1', 'أموكسيسيلين', 'أموكسيل', 'كبسولات 500 مجم', 0, 2800),
    // أصناف لإشعارات تجريبية في شاشة الإشعارات
    _item('i12', 'ph3', 'أموكسيسيلين', 'أموكسيل', 'كبسولات 500 مجم', 5, 4400),
    _item('i13', 'ph2', 'أنسولين', 'لانتوس', '100 وحدة', 4, 9800),
    // نافد في كل الصيدليات: لتجربة شاشة «الدواء غير متوفر»
    _item('i8', 'ph1', 'أوميبرازول', 'لوسك', 'كبسولات 20 مجم', 0, 3900),
    _item('i9', 'ph2', 'أوميبرازول', 'لوسك', 'كبسولات 20 مجم', 0, 3900),
  ];

  @override
  Future<List<SearchResult>> searchAvailable(String query) async {
    final results = <SearchResult>[];
    for (final item in _items) {
      if (item.quantity <= 0 || !item.matchesQuery(query)) continue;
      final pharmacy = await _pharmacies.getPharmacy(item.pharmacyId);
      if (pharmacy == null) continue;
      results.add(SearchResult(item: item, pharmacy: pharmacy));
    }
    return results;
  }

  @override
  Future<List<InventoryItem>> listByPharmacy(String pharmacyId) async =>
      _items.where((i) => i.pharmacyId == pharmacyId).toList();

  @override
  Future<InventoryItem> addItem(InventoryItem item) async {
    final duplicate = _items.any((i) =>
        i.pharmacyId == item.pharmacyId &&
        i.searchKey == item.searchKey &&
        normalizeKey(i.formStrength) == normalizeKey(item.formStrength));
    if (duplicate) {
      throw const InventoryException(
          'هذا الصنف موجود بالفعل في مخزونك، يمكنك تعديله بدلاً من إضافته');
    }
    _items.add(item);
    return item;
  }

  @override
  Future<InventoryItem> updateItem(InventoryItem item) async {
    final index = _items.indexWhere((i) => i.itemId == item.itemId);
    if (index < 0) throw const InventoryException('الصنف غير موجود');

    final duplicate = _items.any((i) =>
        i.itemId != item.itemId &&
        i.pharmacyId == item.pharmacyId &&
        i.searchKey == item.searchKey &&
        normalizeKey(i.formStrength) == normalizeKey(item.formStrength));
    if (duplicate) {
      throw const InventoryException(
          'يوجد صنف آخر بالاسم والتركيز نفسيهما في مخزونك');
    }

    final saved = item.copyWith(updatedAt: DateTime.now());
    _items[index] = saved;
    return saved;
  }

  @override
  Future<void> deleteItem(String itemId) async {
    _items.removeWhere((i) => i.itemId == itemId);
  }
}
