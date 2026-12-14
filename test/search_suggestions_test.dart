import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/app.dart';
import 'package:pharmacy_app/data/medicine_catalog.dart';

void main() {
  group('SampleMedicineCatalog', () {
    const catalog = SampleMedicineCatalog();

    test('الاقتراحات العلمية فقط افتراضياً', () async {
      expect(await catalog.suggest('بنادو'), isEmpty);
    });

    test('تضمين الأسماء التجارية للبحث', () async {
      expect(await catalog.suggest('بنادو', includeTradeNames: true),
          ['بنادول']);
    });

    test('تصحيح الخطأ الإملائي: حرف ناقص', () async {
      expect(await catalog.suggest('باراسيتمول'), contains('باراسيتامول'));
    });

    test('تصحيح الخطأ الإملائي: حرف زائد أو مستبدل', () async {
      expect(await catalog.suggest('باراسيتاامول'), contains('باراسيتامول'));
      expect(await catalog.suggest('ميتفورمين'.replaceAll('ف', 'ق')),
          contains('ميتفورمين'));
    });

    test('نص بعيد جداً لا يعطي اقتراحات', () async {
      expect(await catalog.suggest('كمبيوتر'), isEmpty);
    });

    test('المطابقات المباشرة تسبق التصحيحات', () async {
      final r = await catalog.suggest('باراسيتامول');
      expect(r.first, 'باراسيتامول');
      expect(r[1], 'باراسيتامول + كافيين');
    });

    test('لا تتجاوز خمسة اقتراحات', () async {
      expect((await catalog.suggest('سي', includeTradeNames: true)).length,
          lessThanOrEqualTo(5));
    });
  });

  group('خانة البحث في الرئيسية', () {
    Future<void> pumpApp(WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const PharmacyApp());
      await tester.pumpAndSettle();
    }

    final field = find.byType(TextField);

    testWidgets('تظهر اقتراحات أثناء الكتابة', (tester) async {
      await pumpApp(tester);

      await tester.enterText(field, 'باراس');
      await tester.pumpAndSettle();

      expect(find.text('باراسيتامول'), findsOneWidget);
      expect(find.text('باراسيتامول + كافيين'), findsOneWidget);
    });

    testWidgets('الضغط على اقتراح يكمل النص دون بدء البحث', (tester) async {
      await pumpApp(tester);

      await tester.enterText(field, 'باراس');
      await tester.pumpAndSettle();
      await tester.tap(find.text('باراسيتامول + كافيين'));
      await tester.pumpAndSettle();

      expect(find.text('باراسيتامول + كافيين'), findsOneWidget); // في الخانة فقط
      expect(find.text('نتائج البحث'), findsNothing); // لم ننتقل
    });

    testWidgets('يقترح تصحيح الكلمة المكتوبة خطأً', (tester) async {
      await pumpApp(tester);

      await tester.enterText(field, 'باراسيتمول');
      await tester.pumpAndSettle();

      expect(find.text('باراسيتامول'), findsOneWidget);
    });

    testWidgets('تظهر الأسماء التجارية', (tester) async {
      await pumpApp(tester);

      await tester.enterText(field, 'بنادو');
      await tester.pumpAndSettle();

      expect(find.text('بنادول'), findsOneWidget);
    });

    testWidgets('حرف واحد لا يظهر اقتراحات', (tester) async {
      await pumpApp(tester);

      await tester.enterText(field, 'ب');
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.north_west), findsNothing);
    });

    testWidgets('زر لوحة المفاتيح يبحث بالنص المكتوب لا بأول اقتراح',
        (tester) async {
      await pumpApp(tester);

      await tester.enterText(field, 'باراس');
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(find.text('نتائج البحث'), findsOneWidget);
      expect(find.text('باراس'), findsOneWidget); // نص البحث كما كُتب
    });

    testWidgets('اقتراحات لا تمنع الضغط على زر «بحث»', (tester) async {
      await pumpApp(tester);

      await tester.enterText(field, 'باراسيتامول');
      await tester.pumpAndSettle();
      await tester.tap(find.text('بحث'));
      await tester.pumpAndSettle();

      expect(find.text('تم العثور على 4 صيدليات'), findsOneWidget);
    });
  });
}
