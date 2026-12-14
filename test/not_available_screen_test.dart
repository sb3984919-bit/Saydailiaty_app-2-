import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/data/sample_availability_matcher.dart';
import 'package:pharmacy_app/data/sample_inventory_repository.dart';
import 'package:pharmacy_app/data/sample_notification_repository.dart';
import 'package:pharmacy_app/data/sample_pharmacy_repository.dart';
import 'package:pharmacy_app/models/inventory_item.dart';
import 'package:pharmacy_app/screens/not_available_screen.dart';

void main() {
  late SampleNotificationRepository notifications;

  /// يعرض الشاشة داخل تطبيق صغير تُسجَّل فيه الوجهات كنصوص.
  Future<void> pumpScreen(WidgetTester tester, String query) async {
    notifications = SampleNotificationRepository();
    await tester.binding.setSurfaceSize(const Size(360, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: NotAvailableScreen(query: query, notifications: notifications),
      onGenerateRoute: (settings) => MaterialPageRoute(
        settings: settings,
        builder: (_) => Scaffold(body: Text('route:${settings.name}')),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('تعرض عناصر الشاشة كما في التصميم', (tester) async {
    await pumpScreen(tester, 'أموكسيسيلين 500 مجم');

    expect(find.text('نتائج البحث'), findsOneWidget); // عنوان الشريط
    expect(find.text('الدواء غير متوفر حالياً'), findsOneWidget);
    expect(
      find.text(
          'لا توجد صيدليات يتوفر لديها دواء «أموكسيسيلين 500 مجم» في الوقت الحالي'),
      findsOneWidget,
    );
    expect(find.text('أشعرني عند التوفر'), findsOneWidget);
    expect(find.text('بحث عن دواء آخر'), findsOneWidget);
    expect(
      find.text(
          'سيصلك إشعار فور إضافة الدواء أو تحديث كميته في أي صيدلية مسجلة بالنظام'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.notifications), findsOneWidget); // في الزر
  });

  testWidgets('«أشعرني عند التوفر» يحفظ الطلب وينتقل للإشعارات',
      (tester) async {
    await pumpScreen(tester, 'ميتفورمين');
    expect((await notifications.listPending()).length, 2);

    await tester.tap(find.text('أشعرني عند التوفر'));
    await tester.pumpAndSettle();

    expect(find.text('route:/notifications'), findsOneWidget);
    expect(find.text('تم تسجيل طلبك، سنخبرك عند توفر الدواء'), findsOneWidget);

    final pending = await notifications.listPending();
    expect(pending.length, 3);
    expect(pending.any((r) => r.medicineName == 'ميتفورمين'), isTrue);
  });

  testWidgets('دواء قيد المتابعة بالفعل لا يتكرر', (tester) async {
    await pumpScreen(tester, 'أنسولين'); // موجود في البيانات التجريبية

    await tester.tap(find.text('أشعرني عند التوفر'));
    await tester.pumpAndSettle();

    expect(find.text('route:/notifications'), findsOneWidget);
    expect(find.text('هذا الدواء قيد المتابعة بالفعل'), findsOneWidget);
    expect((await notifications.listPending()).length, 2);
  });

  testWidgets('«بحث عن دواء آخر» يعود إلى الرئيسية دون حفظ طلب',
      (tester) async {
    await pumpScreen(tester, 'ميتفورمين');

    await tester.tap(find.text('بحث عن دواء آخر'));
    await tester.pumpAndSettle();

    expect(find.text('route:/'), findsOneWidget);
    expect((await notifications.listPending()).length, 2);
  });

  testWidgets('بلا اسم دواء: نص عام وزر الإشعار معطّل', (tester) async {
    await pumpScreen(tester, '  ');

    expect(
      find.text('لا توجد صيدليات يتوفر لديها هذا الدواء في الوقت الحالي'),
      findsOneWidget,
    );
    final button = tester.widget<ElevatedButton>(find.ancestor(
      of: find.text('أشعرني عند التوفر'),
      matching: find.byType(ElevatedButton),
    ));
    expect(button.onPressed, isNull);
  });

  test('الدورة الكاملة: طلب من الشاشة ثم توفر الدواء يصل كإشعار', () async {
    final repo = SampleNotificationRepository();
    await repo.createRequest('ميتفورمين'); // ما تفعله «أشعرني عند التوفر»

    final pharmacies = SamplePharmacyRepository(delay: Duration.zero);
    final matcher = SampleAvailabilityMatcher(notifications: repo);
    final item = InventoryItem.create(
      pharmacyId: 'ph2',
      scientificName: 'ميتفورمين',
      formStrength: 'أقراص 500 مجم',
      quantity: 25,
      price: 3000,
    );
    await SampleInventoryRepository(pharmacies: pharmacies).addItem(item);

    final pharmacy = (await pharmacies.getPharmacy('ph2'))!;
    expect(await matcher.onItemSaved(item: item, pharmacy: pharmacy), 1);

    final received = await repo.listReceived();
    expect(received.first.title, 'توفر دواء ميتفورمين');
    expect(received.first.body, contains('صيدلية النيل'));
    expect((await repo.listPending()).any((r) => r.medicineName == 'ميتفورمين'),
        isFalse);
  });
}
