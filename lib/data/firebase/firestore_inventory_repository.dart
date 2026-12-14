import 'package:cloud_firestore/cloud_firestore.dart'
    show CollectionReference, FirebaseFirestore;

import '../../core/text_utils.dart';
import '../../models/inventory_item.dart';
import '../../models/pharmacy.dart';
import '../../models/search_result.dart';
import '../inventory_repository.dart';
import '../pharmacy_repository.dart';
import 'firestore_mappers.dart';

/// مستودع الأصناف فوق Firestore: `inventory_items/{id}`.
class FirestoreInventoryRepository implements InventoryRepository {
  FirestoreInventoryRepository({
    required PharmacyRepository pharmacies,
    FirebaseFirestore? db,
  })  : _pharmacies = pharmacies,
        _db = db ?? FirebaseFirestore.instance;

  final PharmacyRepository _pharmacies;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _items =>
      _db.collection('inventory_items');

  /// بحث بالبادئة على حقل: كل ما يبدأ بـ [key].
  Future<List<InventoryItem>> _prefixQuery(String field, String key) async {
    final snap = await _items
        .where(field, isGreaterThanOrEqualTo: key)
        .where(field, isLessThan: '$key\uf8ff')
        .get();
    return [
      for (final d in snap.docs) InventoryMapper.fromData(d.id, d.data()),
    ];
  }

  @override
  Future<List<SearchResult>> searchAvailable(String query) async {
    final key = normalizeKey(query).split(' ').first;
    if (key.isEmpty) return [];

    // Firestore يبحث بالبادئة فقط: نبحث في الاسم العلمي ثم التجاري، ونوحّد النتائج.
    final found = <String, InventoryItem>{};
    for (final field in const ['searchKey', 'tradeKey']) {
      for (final item in await _prefixQuery(field, key)) {
        found[item.itemId] = item;
      }
    }

    // نبقي المتوفر الذي يطابق كل كلمات البحث (التدقيق في التطبيق).
    final items = found.values
        .where((i) => i.quantity > 0 && i.matchesQuery(query))
        .toList();
    if (items.isEmpty) return [];

    // نقرأ كل صيدلية مرة واحدة مهما تكرر ظهورها.
    final pharmacies = <String, Pharmacy>{};
    for (final id in items.map((i) => i.pharmacyId).toSet()) {
      final p = await _pharmacies.getPharmacy(id);
      if (p != null) pharmacies[id] = p;
    }

    return [
      for (final item in items)
        if (pharmacies[item.pharmacyId] != null)
          SearchResult(item: item, pharmacy: pharmacies[item.pharmacyId]!),
    ];
  }

  @override
  Future<List<InventoryItem>> listByPharmacy(String pharmacyId) async {
    final snap =
        await _items.where('pharmacyId', isEqualTo: pharmacyId).get();
    final list = [
      for (final d in snap.docs) InventoryMapper.fromData(d.id, d.data()),
    ];
    list.sort((a, b) => a.scientificName.compareTo(b.scientificName));
    return list;
  }

  @override
  Future<InventoryItem> addItem(InventoryItem item) async {
    final duplicate = await _items
        .where('pharmacyId', isEqualTo: item.pharmacyId)
        .where('searchKey', isEqualTo: item.searchKey)
        .where('formStrength', isEqualTo: item.formStrength)
        .limit(1)
        .get();
    if (duplicate.docs.isNotEmpty) {
      throw const InventoryException(
          'هذا الصنف موجود بالفعل في مخزونك، يمكنك تعديله بدلاً من إضافته');
    }
    await _items.doc(item.itemId).set(InventoryMapper.toData(item));
    return item;
  }

  @override
  Future<InventoryItem> updateItem(InventoryItem item) async {
    final saved = item.copyWith(updatedAt: DateTime.now());
    await _items.doc(item.itemId).update(InventoryMapper.toData(saved));
    return saved;
  }

  @override
  Future<void> deleteItem(String itemId) => _items.doc(itemId).delete();
}
