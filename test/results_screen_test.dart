import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/data/inventory_repository.dart';
import 'package:pharmacy_app/data/sample_inventory_repository.dart';
import 'package:pharmacy_app/models/search_result.dart';
import 'package:pharmacy_app/screens/results_screen.dart';

class _EmptyRepository extends SampleInventoryRepository {
  @override
  Future<List<SearchResult>> searchAvailable(String query) async => [];
}

void main() {
  /// يعرض ResultsScreen داخل تطبيق صغير تسجَّل فيه الوجهات كنصوص.
  Future<void> pumpResults(
    WidgetTester tester, {
    String query = 'باراسيتامول 500 مجم',
    InventoryRepository? repository,
    List<String>? calls,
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
      home: ResultsScreen(
        query: query,
        repository: repository,
        onCall: (context, phone) async => calls?.add(phone),
      ),
      onGenerateRoute: (settings) => MaterialPageRoute(
        settings: settings,
        builder: (_) => Scaffold(body: Text('route:${settings.name}')),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('تعرض شريط البحث والعدد وبطاقات الصيدليات الأربع', (tester) async {
    await pumpResults(tester);

    expect(find.text('نتائج البحث'), findsOneWidget);
    expect(find.text('باراسيتامول 500 مجم'), findsOneWidget);
    expect(find.text('تم العثور على 4 صيدليات'), findsOneWidget);

    expect(find.text('صيدلية الشفاء'), findsOneWidget);
    expect(find.text('حي الختمية – شارع السوق'), findsOneWidget);

    // السعر والكمية لا يظهران للمريض في النتائج.
    expect(find.textContaining('السعر'), findsNothing);
    expect(find.textContaining('الكمية'), findsNothing);
    expect(find.textContaining('جنيه'), findsNothing);

    // الكميات 24 و40 (>= 20) ← متوفر، و12 و3 (< 20) ← كمية محدودة.
    expect(find.text('متوفر'), findsNWidgets(2));
    expect(find.text('كمية محدودة'), findsNWidgets(2));
    expect(find.text('كمية قليلة'), findsNothing);
    expect(find.text('اتصال'), findsNWidgets(4));
    expect(find.text('تفاصيل'), findsNWidgets(4));
  });

  testWidgets('«اتصال» يمرّر رقم الصيدلية', (tester) async {
    final calls = <String>[];
    await pumpResults(tester, calls: calls);

    await tester.tap(find.text('اتصال').first);
    await tester.pump();

    expect(calls, ['0912345601']);
  });

  testWidgets('«تفاصيل» ينتقل إلى شاشة تفاصيل الصيدلية', (tester) async {
    await pumpResults(tester);

    await tester.tap(find.text('تفاصيل').first);
    await tester.pumpAndSettle();

    expect(find.text('route:/pharmacy-details'), findsOneWidget);
  });

  testWidgets('عدم وجود نتائج ينتقل إلى «الدواء غير متوفر»', (tester) async {
    await pumpResults(tester, repository: _EmptyRepository());

    expect(find.text('route:/not-available'), findsOneWidget);
  });

  test('صيغة عدد الصيدليات', () {
    expect(pharmaciesCountText(1), 'تم العثور على صيدلية واحدة');
    expect(pharmaciesCountText(2), 'تم العثور على صيدليتين');
    expect(pharmaciesCountText(4), 'تم العثور على 4 صيدليات');
    expect(pharmaciesCountText(10), 'تم العثور على 10 صيدليات');
    expect(pharmaciesCountText(11), 'تم العثور على 11 صيدلية');
  });
}
