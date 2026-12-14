import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/text_utils.dart';
import 'package:pharmacy_app/data/sample_inventory_repository.dart';
import 'package:pharmacy_app/models/inventory_item.dart';

InventoryItem _item(int qty) => InventoryItem(
      itemId: 'i',
      pharmacyId: 'p',
      scientificName: 'باراسيتامول',
      searchKey: normalizeKey('باراسيتامول'),
      tradeName: 'بنادول',
      formStrength: 'أقراص 500 مجم',
      quantity: qty,
      price: 1500,
      updatedAt: DateTime(2026, 1, 1),
    );

void main() {
  test('حالة المخزون حسب الكمية', () {
    expect(_item(0).status, StockStatus.out);
    expect(_item(3).status, StockStatus.low);
    expect(_item(5).status, StockStatus.low);
    expect(_item(6).status, StockStatus.available);
    expect(_item(12).status, StockStatus.available);
  });

  test('مطابقة الصنف لنص البحث', () {
    final item = _item(10);
    expect(item.matchesQuery('باراسيتامول'), isTrue);
    expect(item.matchesQuery('باراسيتامول 500 مجم'), isTrue);
    expect(item.matchesQuery('  بنادول '), isTrue);
    expect(item.matchesQuery('إيبوبروفين'), isFalse);
    expect(item.matchesQuery(''), isFalse);
  });

  test('normalizeKey يوحّد الحروف العربية', () {
    expect(normalizeKey('أموكسيسيلين'), 'اموكسيسيلين');
    expect(normalizeKey('  Paracetamol  '), 'paracetamol');
  });

  test('تنسيق الأرقام', () {
    expect(formatNumber(1500), '1500');
    expect(formatNumber(1500.5), '1500.50');
  });

  group('البيانات التجريبية', () {
    final repo = SampleInventoryRepository();

    test('باراسيتامول: 4 صيدليات بالترتيب المتفق مع التصميم', () async {
      final r = await repo.searchAvailable('باراسيتامول');
      expect(r.map((e) => e.pharmacy.name), [
        'صيدلية الشفاء',
        'صيدلية النيل',
        'صيدلية الأمل',
        'صيدلية المدينة',
      ]);
      expect(r.map((e) => e.item.quantity), [24, 12, 3, 40]);
    });

    test('النافد لا يظهر في النتائج', () async {
      expect(await repo.searchAvailable('أوميبرازول'), isEmpty);
    });

    test('نص غير موجود أو فارغ لا يعطي نتائج', () async {
      expect(await repo.searchAvailable('xyz'), isEmpty);
      expect(await repo.searchAvailable('   '), isEmpty);
    });
  });
}
