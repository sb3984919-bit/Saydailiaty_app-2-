import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/data/location_service.dart';
import 'package:pharmacy_app/data/sample_pharmacy_repository.dart';
import 'package:pharmacy_app/screens/profile_screen.dart';

class _FakeLocation implements LocationService {
  _FakeLocation({this.point, this.error});

  final GeoPoint? point;
  final LocationException? error;

  @override
  Future<GeoPoint> getCurrentLocation() async {
    if (error != null) throw error!;
    return point!;
  }
}

void main() {
  late SamplePharmacyRepository repo;

  /// يعرض الشاشة لصيدلية بملف غير مكتمل (ph5) داخل تطبيق صغير.
  Future<void> pumpProfile(
    WidgetTester tester, {
    String id = 'ph5',
    LocationService? location,
  }) async {
    repo = SamplePharmacyRepository(delay: Duration.zero);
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
      home: ProfileScreen(
        pharmacyId: id,
        repository: repo,
        locationService:
            location ?? _FakeLocation(point: const GeoPoint(15.451, 36.4)),
      ),
      onGenerateRoute: (settings) => MaterialPageRoute(
        settings: settings,
        builder: (_) => Scaffold(body: Text('route:${settings.name}')),
      ),
    ));
    await tester.pumpAndSettle();
  }

  // ترتيب الحقول: الاسم، العنوان، الهاتف، ساعات العمل.
  Finder field(int i) => find.byType(TextFormField).at(i);

  testWidgets('تعرض عناصر الشاشة كما في التصميم', (tester) async {
    await pumpProfile(tester);

    expect(find.text('إعداد ملف الصيدلية'), findsOneWidget);
    expect(find.text('الخطوة الأخيرة قبل البدء'), findsOneWidget);
    for (final label in [
      'اسم الصيدلية',
      'العنوان',
      'رقم الهاتف',
      'ساعات العمل',
      'موقع الصيدلية على الخريطة',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text('تحديد موقعي الحالي'), findsOneWidget);
    expect(find.text('حفظ ومتابعة'), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(find.byIcon(Icons.smartphone), findsOneWidget);
    expect(find.byIcon(Icons.access_time), findsOneWidget);
  });

  testWidgets('تملأ الاسم والهاتف من بيانات التسجيل', (tester) async {
    await pumpProfile(tester);

    expect(find.text('صيدلية جديدة'), findsOneWidget);
    expect(find.text('0912345605'), findsOneWidget);
  });

  testWidgets('صيدلية غير موجودة تعرض رسالة خطأ', (tester) async {
    await pumpProfile(tester, id: 'nope');

    expect(find.text('تعذر تحميل بيانات الصيدلية'), findsOneWidget);
    expect(find.text('حفظ ومتابعة'), findsNothing);
  });

  testWidgets('الحفظ بلا عنوان وبلا موقع يعرض الأخطاء ولا ينتقل',
      (tester) async {
    await pumpProfile(tester);

    await tester.tap(find.text('حفظ ومتابعة'));
    await tester.pumpAndSettle();

    expect(find.text('العنوان مطلوب'), findsOneWidget);
    expect(find.text('حدد موقع الصيدلية بالضغط على «تحديد موقعي الحالي»'),
        findsOneWidget);
    expect(find.textContaining('route:'), findsNothing);
  });

  testWidgets('رقم هاتف أقل من 10 أرقام يُرفض', (tester) async {
    await pumpProfile(tester);

    await tester.enterText(field(2), '12345');
    await tester.tap(find.text('حفظ ومتابعة'));
    await tester.pumpAndSettle();

    expect(find.text('رقم الهاتف يجب أن يتكون من 10 أرقام'), findsOneWidget);
  });

  testWidgets('تحديد الموقع ينجح ويعرض الإحداثيات', (tester) async {
    await pumpProfile(tester);

    await tester.tap(find.text('تحديد موقعي الحالي'));
    await tester.pumpAndSettle();

    expect(find.text('تم تحديد موقعك'), findsOneWidget);
    expect(find.text('خط العرض 15.4510 • خط الطول 36.4000'), findsOneWidget);
  });

  testWidgets('رفض إذن الموقع يعرض رسالة ولا يحدد موقعاً', (tester) async {
    await pumpProfile(
      tester,
      location: _FakeLocation(
        error: const LocationException(
          'لم يتم السماح بالوصول إلى الموقع',
          LocationErrorCode.permissionDenied,
        ),
      ),
    );

    await tester.tap(find.text('تحديد موقعي الحالي'));
    await tester.pumpAndSettle();

    expect(find.text('لم يتم السماح بالوصول إلى الموقع'), findsOneWidget);
    expect(find.textContaining('خط العرض'), findsNothing);
  });

  testWidgets('حفظ ناجح ينتقل إلى المخزون ويكمل الملف', (tester) async {
    await pumpProfile(tester);

    await tester.enterText(field(1), 'حي الختمية – شارع السوق');
    await tester.enterText(field(3), '8 صباحاً – 11 مساءً');
    await tester.tap(find.text('تحديد موقعي الحالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ ومتابعة'));
    await tester.pumpAndSettle();

    expect(find.text('route:/inventory'), findsOneWidget);

    final saved = await repo.getPharmacy('ph5');
    expect(saved!.address, 'حي الختمية – شارع السوق');
    expect(saved.workingHours, '8 صباحاً – 11 مساءً');
    expect(saved.latitude, 15.451);
    expect(saved.longitude, 36.4);
    expect(saved.isProfileComplete, isTrue);
  });

  testWidgets('ساعات العمل اختيارية', (tester) async {
    await pumpProfile(tester);

    await tester.enterText(field(1), 'حي الختمية – شارع السوق');
    await tester.tap(find.text('تحديد موقعي الحالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ ومتابعة'));
    await tester.pumpAndSettle();

    expect(find.text('route:/inventory'), findsOneWidget);
    expect((await repo.getPharmacy('ph5'))!.workingHours, isNull);
  });

  testWidgets('تعديل ملف مكتمل: يحفظ ويرجع للشاشة السابقة', (tester) async {
    repo = SamplePharmacyRepository(delay: Duration.zero);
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
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfileScreen(
                    pharmacyId: 'ph1',
                    repository: repo,
                    locationService:
                        _FakeLocation(point: const GeoPoint(15.451, 36.4)),
                  ),
                ),
              ),
              child: const Text('افتح'),
            ),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('افتح'));
    await tester.pumpAndSettle();

    // وضع التعديل: عنوان فرعي وزر مختلفان، والبيانات الحالية معبأة.
    expect(find.text('تعديل بيانات الصيدلية'), findsOneWidget);
    expect(find.text('حفظ التعديلات'), findsOneWidget);
    expect(find.text('حي الختمية – شارع السوق'), findsOneWidget);

    await tester.enterText(field(0), 'صيدلية الشفاء الجديدة');
    await tester.tap(find.text('حفظ التعديلات'));
    await tester.pumpAndSettle();

    expect(find.text('افتح'), findsOneWidget); // عدنا للشاشة السابقة
    expect(find.text('تم حفظ التعديلات'), findsOneWidget);
    expect((await repo.getPharmacy('ph1'))!.name, 'صيدلية الشفاء الجديدة');
  });
}
