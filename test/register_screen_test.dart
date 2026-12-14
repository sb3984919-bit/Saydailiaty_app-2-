import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/data/sample_auth_service.dart';
import 'package:pharmacy_app/screens/register_screen.dart';

void main() {
  late SampleAuthService service;

  /// يعرض شاشة التسجيل داخل تطبيق صغير تُسجَّل فيه الوجهات كنصوص.
  Future<void> pumpRegister(WidgetTester tester) async {
    service = SampleAuthService(delay: Duration.zero);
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
      home: RegisterScreen(authService: service),
      onGenerateRoute: (settings) => MaterialPageRoute(
        settings: settings,
        builder: (_) => Scaffold(body: Text('route:${settings.name}')),
      ),
    ));
    await tester.pumpAndSettle();
  }

  // ترتيب الحقول: الاسم، الهاتف، البريد، كلمة المرور، التأكيد.
  Future<void> fill(
    WidgetTester tester, {
    String name = 'صيدلية الرحمة',
    String phone = '0911112222',
    String email = 'rahma@example.com',
    String password = 'secret1',
    String? confirm,
  }) async {
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), name);
    await tester.enterText(fields.at(1), phone);
    await tester.enterText(fields.at(2), email);
    await tester.enterText(fields.at(3), password);
    await tester.enterText(fields.at(4), confirm ?? password);
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pumpAndSettle();
  }

  testWidgets('تعرض عناصر الشاشة كما في التصميم', (tester) async {
    await pumpRegister(tester);

    expect(find.text('إنشاء حساب صيدلية'), findsOneWidget);
    for (final label in [
      'اسم الصيدلية',
      'رقم الهاتف',
      'البريد الإلكتروني',
      'كلمة المرور',
      'تأكيد كلمة المرور',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    for (final hint in [
      'مثال: صيدلية الشفاء',
      '09XXXXXXXX',
      'example@mail.com',
      '6 أحرف على الأقل',
      'أعد كتابة كلمة المرور',
    ]) {
      expect(find.text(hint), findsOneWidget, reason: hint);
    }
    expect(find.text('إنشاء الحساب'), findsOneWidget);
    expect(find.text('لديك حساب بالفعل؟'), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(find.byIcon(Icons.smartphone), findsOneWidget);
    expect(find.byIcon(Icons.mail_outline), findsOneWidget);
    expect(find.byIcon(Icons.lock), findsNWidgets(2));
  });

  testWidgets('الحقول الفارغة تُظهر رسائل التحقق ولا تنتقل', (tester) async {
    await pumpRegister(tester);

    await submit(tester);

    expect(find.text('اسم الصيدلية مطلوب'), findsOneWidget);
    expect(find.text('رقم الهاتف مطلوب'), findsOneWidget);
    expect(find.text('البريد الإلكتروني مطلوب'), findsOneWidget);
    expect(find.text('كلمة المرور مطلوبة'), findsOneWidget);
    expect(find.text('تأكيد كلمة المرور مطلوب'), findsOneWidget);
    expect(find.textContaining('route:'), findsNothing);
  });

  testWidgets('اسم قصير جداً يُرفض', (tester) async {
    await pumpRegister(tester);

    await fill(tester, name: 'اب');
    await submit(tester);

    expect(find.text('اسم الصيدلية يجب أن يكون من 3 إلى 60 حرفاً'),
        findsOneWidget);
  });

  testWidgets('رقم هاتف أقل من 10 أرقام يُرفض', (tester) async {
    await pumpRegister(tester);

    await fill(tester, phone: '12345');
    await submit(tester);

    expect(find.text('رقم الهاتف يجب أن يتكون من 10 أرقام'), findsOneWidget);
  });

  testWidgets('حقل الهاتف يقبل الأرقام فقط وبحد أقصى 10', (tester) async {
    await pumpRegister(tester);

    await tester.enterText(find.byType(TextFormField).at(1), '09ab12345678901');
    await tester.pump();

    expect(find.text('0912345678'), findsOneWidget);
  });

  testWidgets('بريد بصيغة خاطئة يُرفض', (tester) async {
    await pumpRegister(tester);

    await fill(tester, email: 'abc');
    await submit(tester);

    expect(find.text('صيغة البريد الإلكتروني غير صحيحة'), findsOneWidget);
  });

  testWidgets('كلمة مرور أقل من 6 أحرف تُرفض', (tester) async {
    await pumpRegister(tester);

    await fill(tester, password: '12345');
    await submit(tester);

    expect(find.text('كلمة المرور يجب ألا تقل عن 6 أحرف'), findsOneWidget);
  });

  testWidgets('كلمتا المرور غير المتطابقتين تُرفضان', (tester) async {
    await pumpRegister(tester);

    await fill(tester, password: 'secret1', confirm: 'secret2');
    await submit(tester);

    expect(find.text('كلمتا المرور غير متطابقتين'), findsOneWidget);
    expect(find.textContaining('route:'), findsNothing);
  });

  testWidgets('البريد المسجل مسبقاً يعرض خطأ تحت الحقل ويزول عند التعديل',
      (tester) async {
    await pumpRegister(tester);

    await fill(tester, email: 'shifa@example.com');
    await submit(tester);

    expect(find.text('هذا البريد الإلكتروني مسجل مسبقاً'), findsOneWidget);
    expect(find.textContaining('route:'), findsNothing);

    // تعديل البريد يزيل الخطأ.
    await tester.enterText(find.byType(TextFormField).at(2), 'other@example.com');
    await tester.pump();
    expect(find.text('هذا البريد الإلكتروني مسجل مسبقاً'), findsNothing);
  });

  testWidgets('تسجيل ناجح ينتقل إلى الملف التعريفي وينشئ الحساب',
      (tester) async {
    await pumpRegister(tester);

    await fill(tester);
    await submit(tester);

    expect(find.text('route:/profile-setup'), findsOneWidget);

    // الحساب الجديد يمكنه الدخول، وملفه غير مكتمل.
    final result =
        await service.signIn(email: 'rahma@example.com', password: 'secret1');
    expect(result.profileComplete, isFalse);
  });

  testWidgets('رابط تسجيل الدخول ينتقل إلى شاشة الدخول', (tester) async {
    await pumpRegister(tester);

    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(find.text('route:/login'), findsOneWidget);
  });
}
