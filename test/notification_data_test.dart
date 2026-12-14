import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/text_utils.dart';
import 'package:pharmacy_app/data/sample_availability_matcher.dart';
import 'package:pharmacy_app/data/sample_inventory_repository.dart';
import 'package:pharmacy_app/data/sample_notification_repository.dart';
import 'package:pharmacy_app/data/sample_pharmacy_repository.dart';
import 'package:pharmacy_app/models/inventory_item.dart';
import 'package:pharmacy_app/models/notification_request.dart';

void main() {
  group('relativeTimeText', () {
    final now = DateTime(2026, 11, 22, 12);
    String t(Duration ago) => relativeTimeText(now.subtract(ago), now);

    test('دقائق', () {
      expect(t(const Duration(seconds: 20)), 'الآن');
      expect(t(const Duration(minutes: 1)), 'قبل دقيقة');
      expect(t(const Duration(minutes: 2)), 'قبل دقيقتين');
      expect(t(const Duration(minutes: 5)), 'قبل 5 دقائق');
      expect(t(const Duration(minutes: 11)), 'قبل 11 دقيقة');
    });

    test('ساعات', () {
      expect(t(const Duration(hours: 1)), 'قبل ساعة');
      expect(t(const Duration(hours: 2)), 'قبل ساعتين');
      expect(t(const Duration(hours: 5)), 'قبل 5 ساعات');
      expect(t(const Duration(hours: 12)), 'قبل 12 ساعة');
    });

    test('أيام', () {
      expect(t(const Duration(days: 1)), 'أمس');
      expect(t(const Duration(days: 2)), 'قبل يومين');
      expect(t(const Duration(days: 3)), 'قبل 3 أيام');
      expect(t(const Duration(days: 12)), 'قبل 12 يوماً');
      expect(t(const Duration(days: 60)), '23/9/2026');
    });
  });

  group('SampleNotificationRepository', () {
    late SampleNotificationRepository repo;
    setUp(() => repo = SampleNotificationRepository());

    test('البيانات الأولية: متابعتان و3 إشعارات الأحدث أولاً', () async {
      expect((await repo.listPending()).length, 2);
      final received = await repo.listReceived();
      expect(received.length, 3);
      expect(received.first.title, 'توفر دواء أموكسيسيلين');
      expect(received.first.isRead, isFalse);
      expect(received.skip(1).every((r) => r.isRead), isTrue);
      expect(received.first.sentAt!.isAfter(received.last.sentAt!), isTrue);
    });

    test('createRequest يسجل طلباً جديداً ولا يكرر المنتظر', () async {
      final a = await repo.createRequest('  ميتفورمين ');
      final b = await repo.createRequest('ميتفورمين');
      expect(a.requestId, b.requestId);
      expect(a.status, RequestStatus.pending);
      expect(a.medicineName, 'ميتفورمين');
      expect((await repo.listPending()).length, 3);
    });

    test('cancel ينقل الطلب من المتابعة', () async {
      final r = (await repo.listPending()).first;
      await repo.cancel(r.requestId);
      expect((await repo.listPending()).any((x) => x.requestId == r.requestId),
          isFalse);
      // الإلغاء لا يؤثر على الإشعارات الواردة.
      expect((await repo.listReceived()).length, 3);
    });

    test('markRead يزيل علامة غير مقروء', () async {
      final r = (await repo.listReceived()).first;
      await repo.markRead(r.requestId);
      expect((await repo.listReceived()).first.isRead, isTrue);
    });
  });

  group('SampleAvailabilityMatcher', () {
    late SampleNotificationRepository notifications;
    late SampleAvailabilityMatcher matcher;
    late SampleInventoryRepository inventory;
    late InventoryItem outOfStock; // أموكسيسيلين في صيدلية الشفاء (نافد)

    setUp(() async {
      notifications = SampleNotificationRepository();
      matcher = SampleAvailabilityMatcher(notifications: notifications);
      inventory = SampleInventoryRepository(
          pharmacies: SamplePharmacyRepository(delay: Duration.zero));
      outOfStock = (await inventory.listByPharmacy('ph1'))
          .firstWhere((i) => i.itemId == 'i11');
      expect(outOfStock.quantity, 0);
    });

    Future<int> run(InventoryItem item, InventoryItem? previous) async {
      final pharmacy =
          await SamplePharmacyRepository(delay: Duration.zero).getPharmacy('ph1');
      return matcher.onItemSaved(
          item: item, previous: previous, pharmacy: pharmacy!);
    }

    test('صنف نافد يتوفر يحوّل الطلب المطابق إلى إشعار وارد', () async {
      final restocked = outOfStock.copyWith(quantity: 10);
      expect(await run(restocked, outOfStock), 1);

      final received = await notifications.listReceived();
      expect(received.length, 4);
      final latest = received.first;
      expect(latest.title, 'توفر دواء أموكسيسيلين');
      expect(latest.body, 'أصبح متوفراً في صيدلية الشفاء – 10 علب');
      expect(latest.matchedPharmacyId, 'ph1');
      expect(latest.isRead, isFalse);

      // الطلب المنتظر 'أموكسيسيلين 500 مجم' أُرسل، وبقي 'أنسولين'.
      expect((await notifications.listPending()).map((r) => r.medicineName),
          ['أنسولين']);
    });

    test('لا إشعار إذا كان الصنف متوفراً من قبل', () async {
      final inStock = outOfStock.copyWith(quantity: 8);
      expect(await run(inStock.copyWith(quantity: 30), inStock), 0);
      expect((await notifications.listReceived()).length, 3);
    });

    test('لا إشعار عند بقاء الكمية صفراً أو لصنف لا يطابق أي طلب', () async {
      expect(await run(outOfStock, outOfStock), 0);
      final other = (await inventory.listByPharmacy('ph1'))
          .firstWhere((i) => i.itemId == 'i1');
      expect(await run(other.copyWith(quantity: 50), null), 0);
    });

    test('الطلب يُشعر مرة واحدة فقط', () async {
      final restocked = outOfStock.copyWith(quantity: 10);
      expect(await run(restocked, outOfStock), 1);
      expect(await run(restocked, outOfStock), 0);
    });
  });

  group('حالة التوفر للمريض', () {
    InventoryItem withQty(int q) => InventoryItem.create(
          pharmacyId: 'ph1',
          scientificName: 'باراسيتامول',
          formStrength: 'أقراص 500 مجم',
          quantity: q,
          price: 1,
        );

    test('20 فأكثر متوفر، وأقل من 20 كمية محدودة', () {
      expect(withQty(40).isPlentiful, isTrue);
      expect(withQty(24).isPlentiful, isTrue);
      expect(withQty(20).isPlentiful, isTrue);
      expect(withQty(19).isPlentiful, isFalse);
      expect(withQty(3).isPlentiful, isFalse);
    });
  });
}
