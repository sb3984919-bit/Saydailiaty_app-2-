import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/app.dart';
import 'package:pharmacy_app/widgets/coming_soon_screen.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const PharmacyApp());
    await tester.pumpAndSettle();
  }

  testWidgets('تعرض عناصر الشاشة الرئيسية كما في التصميم', (tester) async {
    await pumpApp(tester);

    expect(find.text('صيدليتي'), findsOneWidget);
    expect(find.text('ابحث عن دوائك في صيدليات كسلا'), findsOneWidget);
    expect(find.text('أدخل الاسم العلمي للدواء'), findsOneWidget);
    expect(find.text('بحث'), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(find.text('تسجيل صيدلية'), findsOneWidget);
    expect(find.byIcon(Icons.notifications), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
  });

  testWidgets('البحث بنص فارغ يعرض تنبيهاً ولا ينتقل', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('بحث'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('اكتب اسم الدواء أولاً'), findsOneWidget);
    expect(find.text('نتائج البحث'), findsNothing);
  });

  testWidgets('البحث عن دواء متوفر ينتقل إلى شاشة النتائج', (tester) async {
    await pumpApp(tester);

    await tester.enterText(find.byType(TextField), 'باراسيتامول');
    await tester.tap(find.text('بحث'));
    await tester.pumpAndSettle();

    expect(find.text('نتائج البحث'), findsOneWidget);
    expect(find.text('تم العثور على 4 صيدليات'), findsOneWidget);
  });

  testWidgets('البحث عن دواء غير متوفر ينتقل إلى «الدواء غير متوفر»',
      (tester) async {
    await pumpApp(tester);

    await tester.enterText(find.byType(TextField), 'أوميبرازول');
    await tester.tap(find.text('بحث'));
    await tester.pumpAndSettle();

    expect(find.text('الدواء غير متوفر حالياً'), findsOneWidget);
    expect(find.textContaining('«أوميبرازول»'), findsOneWidget);
    expect(find.text('أشعرني عند التوفر'), findsOneWidget);
  });

  testWidgets('الأزرار والجرس تنتقل إلى الشاشات المحددة', (tester) async {
    await pumpApp(tester);

    // تسجيل الدخول ← شاشة تسجيل دخول الصيدلية (حقيقية).
    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pumpAndSettle();
    expect(find.text('تسجيل دخول الصيدلية'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // تسجيل صيدلية ← شاشة إنشاء الحساب (حقيقية).
    await tester.tap(find.text('تسجيل صيدلية'));
    await tester.pumpAndSettle();
    expect(find.text('إنشاء حساب صيدلية'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // الجرس ← الإشعارات (مؤقتة بعد).
    await tester.tap(find.byIcon(Icons.notifications));
    await tester.pumpAndSettle();
    expect(find.text('الإشعارات'), findsOneWidget);
  });
}
