import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/data/availability_matcher.dart';
import 'package:pharmacy_app/data/sample_availability_matcher.dart';
import 'package:pharmacy_app/data/sample_inventory_repository.dart';
import 'package:pharmacy_app/data/sample_notification_repository.dart';
import 'package:pharmacy_app/data/sample_pharmacy_repository.dart';
import 'package:pharmacy_app/models/inventory_item.dart';
import 'package:pharmacy_app/models/item_form_args.dart';
import 'package:pharmacy_app/models/pharmacy.dart';
import 'package:pharmacy_app/screens/item_form_screen.dart';

class _RecordingMatcher implements AvailabilityMatcher {
  final calls =
      <({InventoryItem item, InventoryItem? previous, String pharmacyId})>[];
  int result = 0;

  @override
  Future<int> onItemSaved({
    required InventoryItem item,
    InventoryItem? previous,
    required Pharmacy pharmacy,
  }) async {
    calls.add((item: item, previous: previous, pharmacyId: pharmacy.pharmacyId));
    return result;
  }
}

void main() {
  late SampleInventoryRepository inventory;
  late _RecordingMatcher matcher;

  /// يعرض شاشة الدواء فوق شاشة أساسية (لتجربة الرجوع منها).
  Future<void> pumpForm(
    WidgetTester tester,
    ItemFormArgs args, {
    AvailabilityMatcher? matcherOverride,
  }) async {
    inventory = SampleInventoryRepository();
    matcher = _RecordingMatcher();
    final navigator = GlobalKey<NavigatorState>();

    await tester.binding.setSurfaceSize(const Size(360, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(
      navigatorKey: navigator,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const Scaffold(body: Text('base')),
    ));

    navigator.currentState!.push(MaterialPageRoute<bool>(
      builder: (_) => ItemFormScreen(
        args: args,
        inventory: inventory,
        pharmacies: SamplePharmacyRepository(delay: Duration.zero),
        matcher: matcherOverride ?? matcher,
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<InventoryItem> itemOf(String id) async {
    final all = await inventory.listByPharmacy('ph1');
    return all.firstWhere((i) => i.itemId == id);
  }

  // ترتيب الحقول: الاسم العلمي، التجاري، الشكل والتركيز، الكمية، السعر.
  Finder field(int index) => find.byType(TextFormField).at(index);

  Future<void> fillNew(
    WidgetTester tester, {
    String scientific = 'ميتفورمين',
    String trade = 'جلوكوفاج',
    String strength = 'أقراص 500 مجم',
    String quantity = '20',
    String price = '3000',
  }) async {
    await tester.enterText(field(0), scientific);
    await tester.pumpAndSettle();
    await tester.enterText(field(1), trade);
    await tester.enterText(field(2), strength);
    await tester.enterText(field(3), quantity);
    await tester.enterText(field(4), price);
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
  }

  const addArgs = ItemFormArgs(pharmacyId: 'ph1');

  testWidgets('وضع الإضافة: عناصر الشاشة بلا زر حذف', (tester) async {
    await pumpForm(tester, addArgs);

    expect(find.text('إضافة دواء'), findsOneWidget);
    for (final label in [
      'الاسم العلمي',
      'الاسم التجاري',
      'الشكل والتركيز',
      'الكمية (علبة)',
      'السعر (جنيه)',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text('حفظ'), findsOneWidget);
    expect(find.text('إلغاء'), findsOneWidget);
    expect(find.text('حذف الدواء'), findsNothing);
  });

  testWidgets('وضع التعديل: يملأ الحقول ويعرض زر الحذف', (tester) async {
    final item = await SampleInventoryRepository().getItemForTest('i1');
    await pumpForm(tester, ItemFormArgs(pharmacyId: 'ph1', item: item));

    expect(find.text('تعديل دواء'), findsOneWidget);
    expect(find.text('باراسيتامول'), findsOneWidget);
    expect(find.text('بنادول'), findsOneWidget);
    expect(find.text('أقراص 500 مجم'), findsOneWidget);
    expect(find.text('24'), findsOneWidget);
    expect(find.text('1500'), findsOneWidget);
    expect(find.text('حذف الدواء'), findsOneWidget);
  });

  testWidgets('الحقول الفارغة تعرض رسائل التحقق ولا ترجع', (tester) async {
    await pumpForm(tester, addArgs);

    await tapSave(tester);

    expect(find.text('الاسم العلمي مطلوب'), findsOneWidget);
    expect(find.text('الشكل والتركيز مطلوب'), findsOneWidget);
    expect(find.text('الكمية مطلوبة'), findsOneWidget);
    expect(find.text('السعر مطلوب'), findsOneWidget);
    expect(find.text('base'), findsNothing); // ما زلنا في الشاشة
  });

  testWidgets('كمية سالبة وسعر نصي يُرفضان', (tester) async {
    await pumpForm(tester, addArgs);

    await fillNew(tester, quantity: '-1', price: 'abc');
    await tapSave(tester);

    expect(find.text('الكمية لا يمكن أن تكون سالبة'), findsOneWidget);
    expect(find.text('السعر يجب أن يكون رقماً'), findsOneWidget);
  });

  testWidgets('الكمية والسعر يقبلان الأرقام العربية', (tester) async {
    await pumpForm(tester, addArgs);

    await fillNew(tester, quantity: '١٢', price: '٢٥٠٠');
    await tapSave(tester);

    final saved = (await inventory.listByPharmacy('ph1'))
        .firstWhere((i) => i.scientificName == 'ميتفورمين');
    expect(saved.quantity, 12);
    expect(saved.price, 2500);
  });

  testWidgets('اقتراحات الاسم العلمي تظهر ويمكن اختيار أحدها', (tester) async {
    await pumpForm(tester, addArgs);

    await tester.enterText(field(0), 'باراسيتامول');
    await tester.pumpAndSettle();

    // النص المكتوب + الاقتراح المطابق تماماً.
    expect(find.text('باراسيتامول'), findsNWidgets(2));
    expect(find.text('باراسيتامول + كافيين'), findsOneWidget);

    await tester.tap(find.text('باراسيتامول + كافيين'));
    await tester.pumpAndSettle();

    // صار الحقل يحمل الاقتراح المختار واختفت القائمة.
    expect(find.text('باراسيتامول'), findsNothing);
    expect(find.text('باراسيتامول + كافيين'), findsOneWidget);
  });

  testWidgets('حفظ صنف جديد يضيفه ويرجع ويستدعي مطابقة الإشعارات',
      (tester) async {
    await pumpForm(tester, addArgs);

    await fillNew(tester);
    await tapSave(tester);

    expect(find.text('base'), findsOneWidget);
    expect(find.text('تمت إضافة الدواء'), findsOneWidget);

    final saved = (await inventory.listByPharmacy('ph1'))
        .firstWhere((i) => i.scientificName == 'ميتفورمين');
    expect(saved.tradeName, 'جلوكوفاج');
    expect(saved.quantity, 20);
    expect(saved.price, 3000);

    expect(matcher.calls, hasLength(1));
    expect(matcher.calls.single.previous, isNull);
    expect(matcher.calls.single.pharmacyId, 'ph1');
    expect(matcher.calls.single.item.itemId, saved.itemId);
  });

  testWidgets('تظهر رسالة عدد الإشعارات المرسلة', (tester) async {
    await pumpForm(tester, addArgs);
    matcher.result = 2;

    await fillNew(tester);
    await tapSave(tester);

    expect(find.textContaining('أُرسل إشعار لـ 2'), findsOneWidget);
  });

  testWidgets('إضافة صنف مكرر تعرض رسالة ولا ترجع', (tester) async {
    await pumpForm(tester, addArgs);

    // باراسيتامول أقراص 500 مجم موجود في مخزون صيدلية الشفاء.
    await fillNew(tester, scientific: 'باراسيتامول', strength: 'أقراص 500 مجم');
    await tapSave(tester);

    expect(find.textContaining('موجود بالفعل في مخزونك'), findsOneWidget);
    expect(find.text('base'), findsNothing);
    expect(matcher.calls, isEmpty);
  });

  testWidgets('تعديل صنف يحفظ التغيير ويمرر الصنف السابق للمطابقة',
      (tester) async {
    final item = await SampleInventoryRepository().getItemForTest('i1');
    await pumpForm(tester, ItemFormArgs(pharmacyId: 'ph1', item: item));

    await tester.enterText(field(3), '30');
    await tester.enterText(field(4), '1700');
    await tapSave(tester);

    expect(find.text('base'), findsOneWidget);
    expect(find.text('تم تحديث الدواء'), findsOneWidget);

    final updated = await itemOf('i1');
    expect(updated.quantity, 30);
    expect(updated.price, 1700);

    expect(matcher.calls.single.previous!.quantity, 24);
    expect(becameAvailable(matcher.calls.single.item,
        matcher.calls.single.previous), isFalse);
  });

  testWidgets('تحويل صنف نافد إلى متوفر يُعدّ «أصبح متوفراً»', (tester) async {
    final item = await SampleInventoryRepository().getItemForTest('i8');
    expect(item.quantity, 0);
    await pumpForm(tester, ItemFormArgs(pharmacyId: 'ph1', item: item));

    await tester.enterText(field(3), '10');
    await tapSave(tester);

    final call = matcher.calls.single;
    expect(call.previous!.quantity, 0);
    expect(call.item.quantity, 10);
    expect(becameAvailable(call.item, call.previous), isTrue);
  });

  testWidgets('«إلغاء» يرجع دون حفظ', (tester) async {
    await pumpForm(tester, addArgs);

    await fillNew(tester);
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();

    expect(find.text('base'), findsOneWidget);
    final all = await inventory.listByPharmacy('ph1');
    expect(all.where((i) => i.scientificName == 'ميتفورمين'), isEmpty);
    expect(matcher.calls, isEmpty);
  });

  testWidgets('«حذف الدواء» يطلب تأكيداً ثم يحذف ويرجع', (tester) async {
    final item = await SampleInventoryRepository().getItemForTest('i1');
    await pumpForm(tester, ItemFormArgs(pharmacyId: 'ph1', item: item));

    await tester.tap(find.text('حذف الدواء'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.tap(find.text('حذف')); // زر التأكيد في النافذة
    await tester.pumpAndSettle();

    expect(find.text('base'), findsOneWidget);
    expect(find.text('تم حذف الدواء'), findsOneWidget);
    final all = await inventory.listByPharmacy('ph1');
    expect(all.any((i) => i.itemId == 'i1'), isFalse);
  });

  testWidgets('إلغاء رسالة تأكيد الحذف يُبقي الصنف', (tester) async {
    final item = await SampleInventoryRepository().getItemForTest('i1');
    await pumpForm(tester, ItemFormArgs(pharmacyId: 'ph1', item: item));

    await tester.tap(find.text('حذف الدواء'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text('إلغاء'),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('base'), findsNothing); // ما زلنا في الشاشة
    final all = await inventory.listByPharmacy('ph1');
    expect(all.any((i) => i.itemId == 'i1'), isTrue);
  });

  testWidgets('حفظ صنف نافد صار متوفراً يرسل إشعاراً فعلياً للمتابعين',
      (tester) async {
    final notifications = SampleNotificationRepository();
    final item = await SampleInventoryRepository().getItemForTest('i11');
    expect(item.quantity, 0);
    await pumpForm(
      tester,
      ItemFormArgs(pharmacyId: 'ph1', item: item),
      matcherOverride: SampleAvailabilityMatcher(notifications: notifications),
    );

    await tester.enterText(field(3), '10');
    await tapSave(tester);

    expect(find.textContaining('أُرسل إشعار لـ 1'), findsOneWidget);
    final received = await notifications.listReceived();
    expect(received.first.body, 'أصبح متوفراً في صيدلية الشفاء – 10 علب');
  });
}

extension on SampleInventoryRepository {
  /// صنف من البيانات التجريبية بمعرّفه (للاختبارات).
  Future<InventoryItem> getItemForTest(String id) async {
    for (final pharmacy in ['ph1', 'ph2', 'ph3', 'ph4']) {
      final items = await listByPharmacy(pharmacy);
      for (final i in items) {
        if (i.itemId == id) return i;
      }
    }
    throw StateError('الصنف غير موجود: $id');
  }
}
