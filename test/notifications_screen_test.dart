import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/data/notification_repository.dart';
import 'package:pharmacy_app/data/sample_inventory_repository.dart';
import 'package:pharmacy_app/data/sample_notification_repository.dart';
import 'package:pharmacy_app/data/sample_pharmacy_repository.dart';
import 'package:pharmacy_app/models/inventory_item.dart';
import 'package:pharmacy_app/models/notification_request.dart';
import 'package:pharmacy_app/models/search_result.dart';
import 'package:pharmacy_app/screens/notifications_screen.dart';
import 'package:pharmacy_app/widgets/follow_chip.dart';

/// مستودع إشعارات فارغ لاختبار الحالات الفارغة.
class _EmptyNotifications implements NotificationRepository {
  @override
  Future<List<NotificationRequest>> listPending() async => [];
  @override
  Future<List<NotificationRequest>> listReceived() async => [];
  @override
  Future<NotificationRequest> createRequest(String medicineName) =>
      throw UnimplementedError();
  @override
  Future<void> cancel(String requestId) async {}
  @override
  Future<void> markRead(String requestId) async {}
  @override
  Future<List<NotificationRequest>> pendingMatching(InventoryItem item) async =>
      [];
  @override
  Future<void> markSent(String requestId,
      {required String pharmacyId,
      required String title,
      required String body}) async {}
}

void main() {
  // الظهر، حتى تتطابق الأيام التقويمية مع فروق الساعات في البيانات التجريبية.
  final fixedNow = DateTime(2026, 11, 22, 12);

  late SampleNotificationRepository notifications;
  Object? lastRouteArgs;

  Future<void> pumpScreen(
    WidgetTester tester, {
    NotificationRepository? repo,
    Future<void> Function(SampleNotificationRepository)? setup,
  }) async {
    notifications = SampleNotificationRepository(clock: () => fixedNow);
    if (setup != null) await setup(notifications);
    lastRouteArgs = null;
    final pharmacies = SamplePharmacyRepository(delay: Duration.zero);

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
      home: NotificationsScreen(
        notifications: repo ?? notifications,
        inventory: SampleInventoryRepository(pharmacies: pharmacies),
        pharmacies: pharmacies,
        now: () => fixedNow,
      ),
      onGenerateRoute: (settings) {
        lastRouteArgs = settings.arguments;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => Scaffold(body: Text('route:${settings.name}')),
        );
      },
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('تعرض الأدوية قيد المتابعة وآخر الإشعارات كما في التصميم',
      (tester) async {
    await pumpScreen(tester);

    expect(find.text('الإشعارات'), findsOneWidget);
    expect(find.text('أدوية قيد المتابعة'), findsOneWidget);
    expect(find.text('أموكسيسيلين 500 مجم'), findsOneWidget);
    expect(find.text('أنسولين'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsNWidgets(2));

    expect(find.text('آخر الإشعارات'), findsOneWidget);
    expect(find.text('توفر دواء أموكسيسيلين'), findsNWidgets(2));
    expect(find.text('تحديث كمية أنسولين'), findsOneWidget);
    expect(find.text('أصبح متوفراً في صيدلية الشفاء – 12 علبة'), findsOneWidget);
    expect(find.text('عادت الكمية للتوفر في صيدلية النيل'), findsOneWidget);
    expect(find.text('أصبح متوفراً في صيدلية الأمل – 5 علب'), findsOneWidget);

    expect(find.text('قبل ساعتين'), findsOneWidget);
    expect(find.text('أمس'), findsOneWidget);
    expect(find.text('قبل 3 أيام'), findsOneWidget);
    expect(find.text('عرض الصيدلية'), findsNWidgets(3));

    // إشعار واحد غير مقروء فقط.
    expect(find.byKey(const ValueKey('unread-dot')), findsOneWidget);
  });

  testWidgets('«×» يلغي متابعة الدواء', (tester) async {
    await pumpScreen(tester);

    final chip = find.ancestor(
        of: find.text('أنسولين'), matching: find.byType(FollowChip));
    await tester.tap(
        find.descendant(of: chip, matching: find.byIcon(Icons.close)));
    await tester.pumpAndSettle();

    expect(find.text('أنسولين'), findsNothing);
    expect(find.text('أموكسيسيلين 500 مجم'), findsOneWidget);
    expect(find.text('تم إلغاء متابعة «أنسولين»'), findsOneWidget);

    final pending = await notifications.listPending();
    expect(pending.map((r) => r.medicineName), ['أموكسيسيلين 500 مجم']);
  });

  testWidgets('«عرض الصيدلية» يفتح التفاصيل ويعلّم الإشعار مقروءاً',
      (tester) async {
    await pumpScreen(tester);

    // أول بطاقة هي الأحدث وغير المقروءة (صيدلية الشفاء).
    await tester.tap(find.text('عرض الصيدلية').first);
    await tester.pumpAndSettle();

    expect(find.text('route:/pharmacy-details'), findsOneWidget);
    final args = lastRouteArgs as SearchResult;
    expect(args.pharmacy.name, 'صيدلية الشفاء');
    expect(args.item.scientificName, 'أموكسيسيلين');

    final received = await notifications.listReceived();
    expect(received.first.isRead, isTrue);
  });

  testWidgets('إشعار لصنف لم يعد مسجلاً يعرض رسالة ولا ينتقل', (tester) async {
    // إشعار حديث لدواء ليس في مخزون صيدلية المدينة.
    await pumpScreen(tester, setup: (repo) async {
      final r = await repo.createRequest('دواء غير موجود');
      await repo.markSent(r.requestId,
          pharmacyId: 'ph4', title: 'توفر دواء غير موجود', body: 'نص');
    });

    await tester.tap(find.text('عرض الصيدلية').first);
    await tester.pumpAndSettle();

    expect(find.text('لم يعد الدواء مسجلاً في هذه الصيدلية'), findsOneWidget);
    expect(find.textContaining('route:'), findsNothing);
  });

  testWidgets('الحالات الفارغة تعرض رسائل إرشادية', (tester) async {
    await pumpScreen(tester, repo: _EmptyNotifications());

    expect(find.textContaining('لا توجد أدوية قيد المتابعة'), findsOneWidget);
    expect(find.text('لا توجد إشعارات بعد'), findsOneWidget);
    expect(find.text('عرض الصيدلية'), findsNothing);
  });
}
