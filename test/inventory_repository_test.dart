import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/data/availability_matcher.dart';
import 'package:pharmacy_app/data/inventory_repository.dart';
import 'package:pharmacy_app/data/medicine_catalog.dart';
import 'package:pharmacy_app/data/sample_inventory_repository.dart';
import 'package:pharmacy_app/models/inventory_item.dart';

InventoryItem _newItem({
  String name = 'ميتفورمين',
  String form = 'أقراص 500 مجم',
  int qty = 20,
}) =>
    InventoryItem.create(
      pharmacyId: 'ph1',
      scientificName: name,
      tradeName: 'جلوكوفاج',
      formStrength: form,
      quantity: qty,
      price: 3000,
    );

void main() {
  group('InventoryItem.create / copyWith', () {
    test('create ينظّف النص ويولّد المعرّف والمفتاح', () {
      final i = InventoryItem.create(
        pharmacyId: 'ph1',
        scientificName: '  Metformin ',
        tradeName: '   ',
        formStrength: ' أقراص 500 مجم ',
        quantity: 5,
        price: 10,
      );
      expect(i.itemId, isNotEmpty);
      expect(i.scientificName, 'Metformin');
      expect(i.searchKey, 'metformin');
      expect(i.tradeName, isNull);
      expect(i.formStrength, 'أقراص 500 مجم');
    });

    test('المعرّفات فريدة', () {
      expect(_newItem().itemId, isNot(_newItem().itemId));
    });

    test('copyWith يحافظ على الهوية ويعيد توليد المفتاح ويمسح التجاري', () {
      final i = _newItem();
      final j = i.copyWith(scientificName: 'إيبوبروفين', tradeName: '', quantity: 0);
      expect(j.itemId, i.itemId);
      expect(j.pharmacyId, i.pharmacyId);
      expect(j.searchKey, 'ايبوبروفين');
      expect(j.tradeName, isNull);
      expect(j.status, StockStatus.out);
    });
  });

  group('SampleInventoryRepository: إضافة وتعديل وحذف', () {
    late SampleInventoryRepository repo;
    setUp(() => repo = SampleInventoryRepository());

    test('addItem يضيف الصنف إلى مخزون الصيدلية وإلى نتائج البحث', () async {
      final item = _newItem();
      await repo.addItem(item);

      final list = await repo.listByPharmacy('ph1');
      expect(list.any((i) => i.itemId == item.itemId), isTrue);
      expect((await repo.searchAvailable('ميتفورمين')).single.item.itemId,
          item.itemId);
    });

    test('addItem يرفض الصنف المكرر بالتركيز نفسه فقط', () async {
      await repo.addItem(_newItem());
      expect(
        () => repo.addItem(_newItem()),
        throwsA(isA<InventoryException>()),
      );
      // تركيز مختلف مسموح.
      await repo.addItem(_newItem(form: 'أقراص 850 مجم'));
    });

    test('updateItem يحفظ التعديل ويحدّث وقته', () async {
      final item = _newItem();
      await repo.addItem(item);
      final saved =
          await repo.updateItem(item.copyWith(quantity: 7, price: 3500));
      expect(saved.quantity, 7);
      expect(saved.price, 3500);
      expect(saved.updatedAt.isAfter(item.updatedAt) ||
          saved.updatedAt == item.updatedAt, isTrue);

      final list = await repo.listByPharmacy('ph1');
      expect(list.firstWhere((i) => i.itemId == item.itemId).quantity, 7);
    });

    test('updateItem لصنف غير موجود يرمي خطأ', () async {
      expect(
        () => repo.updateItem(_newItem()),
        throwsA(isA<InventoryException>()),
      );
    });

    test('updateItem يرفض تحويل الصنف إلى نسخة مطابقة لصنف آخر', () async {
      final a = _newItem(form: 'أقراص 500 مجم');
      final b = _newItem(form: 'أقراص 850 مجم');
      await repo.addItem(a);
      await repo.addItem(b);
      expect(
        () => repo.updateItem(b.copyWith(formStrength: 'أقراص 500 مجم')),
        throwsA(isA<InventoryException>()),
      );
    });

    test('تعديل الكمية إلى صفر يخفي الصنف من نتائج البحث', () async {
      final i1 = (await repo.searchAvailable('باراسيتامول')).first.item;
      await repo.updateItem(i1.copyWith(quantity: 0));
      final names = (await repo.searchAvailable('باراسيتامول'))
          .map((r) => r.pharmacy.name);
      expect(names, isNot(contains('صيدلية الشفاء')));
    });
  });

  group('becameAvailable', () {
    test('صنف جديد بكمية > 0', () {
      expect(becameAvailable(_newItem(qty: 3), null), isTrue);
      expect(becameAvailable(_newItem(qty: 0), null), isFalse);
    });

    test('من نافد إلى متوفر فقط', () {
      final out = _newItem(qty: 0);
      final inStock = _newItem(qty: 8);
      expect(becameAvailable(out.copyWith(quantity: 5), out), isTrue);
      expect(becameAvailable(inStock.copyWith(quantity: 9), inStock), isFalse);
      expect(becameAvailable(inStock.copyWith(quantity: 0), inStock), isFalse);
    });
  });

  group('SampleMedicineCatalog', () {
    const catalog = SampleMedicineCatalog();

    test('المطابق تماماً أولاً ثم ما يبدأ بالنص', () async {
      expect(await catalog.suggest('باراسيتامول'),
          ['باراسيتامول', 'باراسيتامول + كافيين']);
    });

    test('نص فارغ لا يعطي اقتراحات', () async {
      expect(await catalog.suggest('   '), isEmpty);
    });

    test('يوحّد الحروف العربية في المطابقة', () async {
      expect(await catalog.suggest('اموكسيسيلين'), contains('أموكسيسيلين'));
    });

    test('بحث بجزء من الاسم يجد ما يحتويه', () async {
      expect(await catalog.suggest('كلافيولانيك'),
          ['أموكسيسيلين + كلافيولانيك أسيد']);
    });

    test('لا تزيد الاقتراحات عن خمسة', () async {
      expect((await catalog.suggest('ا')).length, lessThanOrEqualTo(5));
    });
  });
}
