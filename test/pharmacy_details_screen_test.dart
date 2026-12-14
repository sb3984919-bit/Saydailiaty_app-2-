import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/models/inventory_item.dart';
import 'package:pharmacy_app/models/pharmacy.dart';
import 'package:pharmacy_app/models/search_result.dart';
import 'package:pharmacy_app/screens/pharmacy_details_screen.dart';

SearchResult makeResult({
  String? hours = '8 صباحاً – 11 مساءً',
  double? lat = 15.451,
  double? lng = 36.4,
  int quantity = 24,
}) {
  return SearchResult(
    pharmacy: Pharmacy(
      pharmacyId: 'ph1',
      name: 'صيدلية الشفاء',
      email: 'shifa@example.com',
      phone: '0912345678',
      address: 'حي الختمية – شارع السوق',
      workingHours: hours,
      latitude: lat,
      longitude: lng,
      createdAt: DateTime(2026, 1, 1),
    ),
    item: InventoryItem(
      itemId: 'i1',
      pharmacyId: 'ph1',
      scientificName: 'باراسيتامول',
      searchKey: 'باراسيتامول',
      formStrength: 'أقراص 500 مجم',
      quantity: quantity,
      price: 1500,
      updatedAt: DateTime(2026, 1, 1),
    ),
  );
}

void main() {
  Future<void> pumpDetails(
    WidgetTester tester,
    SearchResult result, {
    DateTime? now,
    List<String>? calls,
    List<String>? directions,
  }) async {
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
      home: PharmacyDetailsScreen(
        result: result,
        now: () => now ?? DateTime(2026, 11, 14, 15),
        onCall: (context, phone) async => calls?.add(phone),
        onDirections: (context,
                {required latitude, required longitude, required label}) async =>
            directions?.add('$latitude,$longitude,$label'),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('تعرض عناصر الشاشة كما في التصميم', (tester) async {
    await pumpDetails(tester, makeResult());

    for (final text in [
      'تفاصيل الصيدلية',
      'خريطة موقع الصيدلية',
      'صيدلية الشفاء',
      'مفتوحة الآن',
      'الموقع',
      'حي الختمية – شارع السوق',
      'رقم الهاتف',
      '0912345678',
      'ساعات العمل',
      '8 صباحاً – 11 مساءً',
      'الدواء المطلوب',
      'باراسيتامول أقراص 500 مجم',
      '24 علبة • 1500 جنيه',
      'اتصال بالصيدلية',
      'عرض الاتجاهات',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('خارج ساعات الدوام تظهر «مغلقة الآن»', (tester) async {
    await pumpDetails(tester, makeResult(), now: DateTime(2026, 11, 14, 23, 30));

    expect(find.text('مغلقة الآن'), findsOneWidget);
    expect(find.text('مفتوحة الآن'), findsNothing);
  });

  testWidgets('بلا ساعات عمل لا تظهر شارة الحالة', (tester) async {
    await pumpDetails(tester, makeResult(hours: null));

    expect(find.text('مفتوحة الآن'), findsNothing);
    expect(find.text('مغلقة الآن'), findsNothing);
    expect(find.text('غير محددة'), findsOneWidget);
  });

  testWidgets('«اتصال بالصيدلية» يمرر رقم الهاتف', (tester) async {
    final calls = <String>[];
    await pumpDetails(tester, makeResult(), calls: calls);

    await tester.tap(find.text('اتصال بالصيدلية'));
    await tester.pump();

    expect(calls, ['0912345678']);
  });

  testWidgets('«عرض الاتجاهات» يمرر موقع الصيدلية واسمها', (tester) async {
    final directions = <String>[];
    await pumpDetails(tester, makeResult(), directions: directions);

    await tester.tap(find.text('عرض الاتجاهات'));
    await tester.pump();

    expect(directions, ['15.451,36.4,صيدلية الشفاء']);
  });

  testWidgets('بلا موقع محفوظ تظهر رسالة ولا يفتح الخرائط', (tester) async {
    final directions = <String>[];
    await pumpDetails(tester, makeResult(lat: null, lng: null),
        directions: directions);

    await tester.tap(find.text('عرض الاتجاهات'));
    await tester.pumpAndSettle();

    expect(directions, isEmpty);
    expect(find.text('موقع الصيدلية غير متوفر'), findsOneWidget);
  });

  testWidgets('الكمية القليلة تُعرض بصيغة عربية صحيحة', (tester) async {
    await pumpDetails(tester, makeResult(quantity: 3));

    expect(find.text('3 علب • 1500 جنيه'), findsOneWidget);
  });
}
