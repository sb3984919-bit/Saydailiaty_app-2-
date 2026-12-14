import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/data/auth_service.dart';
import 'package:pharmacy_app/data/sample_inventory_repository.dart';
import 'package:pharmacy_app/data/sample_pharmacy_repository.dart';
import 'package:pharmacy_app/models/item_form_args.dart';
import 'package:pharmacy_app/screens/inventory_screen.dart';

void main() {
  late SampleInventoryRepository inventory;
  late List<RouteSettings> pushed;

  /// يعرض شاشة المخزون لصيدلية معينة، وتُسجَّل الوجهات المفتوحة في [pushed].
  Future<void> pumpInventory(WidgetTester tester, {String id = 'ph1'}) async {
    inventory = SampleInventoryRepository();
    pushed = [];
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
      home: InventoryScreen(
        pharmacyId: id,
        inventory: inventory,
        pharmacies: SamplePharmacyRepository(delay: Duration.zero),
      ),
      onGenerateRoute: (settings) {
        pushed.add(settings);
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => Scaffold(body: Text('route:${settings.name}')),
        );
      },
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('تعرض عناصر الشاشة كما في التصميم', (tester) async {
    await pumpInventory(tester);

    expect(find.text('مخزون الصيدلية'), findsOneWidget);
    expect(find.text('صيدلية الشفاء'), findsOneWidget);
    expect(find.text('ابحث في المخزون'), findsOneWidget);
    expect(find.text('إجمالي الأصناف'), findsOneWidget);
    expect(find.text('نفدت كميتها'), findsOneWidget);
    expect(find.text('إضافة صنف جديد ←'), findsOneWidget);

    // 5 أصناف لصيدلية الشفاء، منها صنفان نافدان.
    expect(find.text('5'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    expect(find.text('باراسيتامول أقراص 500 مجم'), findsOneWidget);
    expect(find.text('الكمية: 24   •   السعر: 1500 جنيه'), findsOneWidget);
    expect(find.text('متوفر'), findsNWidgets(2));
    expect(find.text('قليل'), findsOneWidget);
    expect(find.text('نفد'), findsNWidgets(2));

    expect(find.byIcon(Icons.edit), findsNWidgets(5));
    expect(find.byIcon(Icons.delete), findsNWidgets(5));
    expect(find.byIcon(Icons.add), findsOneWidget);
  });

  testWidgets('البحث يصفّي القائمة دون تغيير الإحصاءات', (tester) async {
    await pumpInventory(tester);

    await tester.enterText(find.byType(TextField), 'باراسيتامول');
    await tester.pump();

    expect(find.text('باراسيتامول أقراص 500 مجم'), findsOneWidget);
    expect(find.text('أنسولين 100 وحدة'), findsNothing);
    expect(find.text('5'), findsOneWidget); // الإجمالي ثابت
  });

  testWidgets('بحث بلا نتائج يعرض رسالة', (tester) async {
    await pumpInventory(tester);

    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pump();

    expect(find.text('لا توجد أصناف مطابقة'), findsOneWidget);
  });

  testWidgets('الحذف بعد التأكيد يزيل الصنف ويحدّث الإحصاءات', (tester) async {
    await pumpInventory(tester);

    await tester.tap(find.byIcon(Icons.delete).first);
    await tester.pumpAndSettle();

    expect(find.text('حذف الصنف'), findsOneWidget);
    expect(find.textContaining('باراسيتامول أقراص 500 مجم» من مخزونك'),
        findsOneWidget);

    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();

    expect(find.text('تم حذف الصنف'), findsOneWidget);
    expect(find.text('باراسيتامول أقراص 500 مجم'), findsNothing);
    expect(find.text('4'), findsOneWidget);
    expect(await inventory.listByPharmacy('ph1'), hasLength(4));
  });

  testWidgets('إلغاء الحذف يُبقي الصنف', (tester) async {
    await pumpInventory(tester);

    await tester.tap(find.byIcon(Icons.delete).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();

    expect(find.text('باراسيتامول أقراص 500 مجم'), findsOneWidget);
    expect(await inventory.listByPharmacy('ph1'), hasLength(5));
  });

  testWidgets('أيقونة التعديل تفتح النموذج بالصنف الحالي', (tester) async {
    await pumpInventory(tester);

    await tester.tap(find.byIcon(Icons.edit).first);
    await tester.pumpAndSettle();

    expect(find.text('route:/item-form'), findsOneWidget);
    final args = pushed.last.arguments as ItemFormArgs;
    expect(args.isEditing, isTrue);
    expect(args.item!.itemId, 'i1');
    expect(args.pharmacyId, 'ph1');
  });

  testWidgets('زر + يفتح نموذج إضافة بلا صنف', (tester) async {
    await pumpInventory(tester);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(find.text('route:/item-form'), findsOneWidget);
    final args = pushed.last.arguments as ItemFormArgs;
    expect(args.isEditing, isFalse);
    expect(args.pharmacyId, 'ph1');
  });

  testWidgets('زر بيانات الصيدلية يفتح شاشة الملف بملف مكتمل', (tester) async {
    await pumpInventory(tester);

    await tester.tap(find.byIcon(Icons.storefront));
    await tester.pumpAndSettle();

    expect(find.text('route:/profile-setup'), findsOneWidget);
    final args = pushed.last.arguments as AuthResult;
    expect(args.pharmacyId, 'ph1');
    expect(args.profileComplete, isTrue);
  });

  testWidgets('مخزون فارغ يعرض رسالة وإحصاءات صفرية', (tester) async {
    await pumpInventory(tester, id: 'ph5');

    expect(find.textContaining('لا توجد أصناف في مخزونك بعد'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2));
  });
}
