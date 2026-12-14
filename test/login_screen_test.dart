import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/data/sample_auth_service.dart';
import 'package:pharmacy_app/screens/login_screen.dart';

void main() {
  /// يعرض شاشة الدخول داخل تطبيق صغير تُسجَّل فيه الوجهات كنصوص.
  Future<void> pumpLogin(WidgetTester tester) async {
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
      home: LoginScreen(authService: SampleAuthService(delay: Duration.zero)),
      onGenerateRoute: (settings) => MaterialPageRoute(
        settings: settings,
        builder: (_) => Scaffold(body: Text('route:${settings.name}')),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, String email, String password) async {
    await tester.enterText(find.byType(TextFormField).at(0), email);
    await tester.enterText(find.byType(TextFormField).at(1), password);
  }

  testWidgets('تعرض عناصر الشاشة كما في التصميم', (tester) async {
    await pumpLogin(tester);

    expect(find.text('صيدليتي'), findsOneWidget);
    expect(find.text('تسجيل دخول الصيدلية'), findsOneWidget);
    expect(find.text('أدخل بياناتك للوصول إلى إدارة المخزون'), findsOneWidget);
    expect(find.text('البريد الإلكتروني'), findsOneWidget);
    expect(find.text('pharmacy@example.com'), findsOneWidget);
    expect(find.text('كلمة المرور'), findsOneWidget);
    expect(find.text('نسيت كلمة المرور؟'), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(find.text('ليس لديك حساب؟'), findsOneWidget);
    expect(find.text('إنشاء حساب صيدلية جديد'), findsOneWidget);
    expect(find.byIcon(Icons.mail_outline), findsOneWidget);
    expect(find.byIcon(Icons.lock), findsOneWidget);
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
  });

  testWidgets('الحقول الفارغة تُظهر رسائل التحقق ولا تنتقل', (tester) async {
    await pumpLogin(tester);

    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(find.text('البريد الإلكتروني مطلوب'), findsOneWidget);
    expect(find.text('كلمة المرور مطلوبة'), findsOneWidget);
    expect(find.textContaining('route:'), findsNothing);
  });

  testWidgets('بريد بصيغة خاطئة يُرفض', (tester) async {
    await pumpLogin(tester);

    await fill(tester, 'abc', '123456');
    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(find.text('صيغة البريد الإلكتروني غير صحيحة'), findsOneWidget);
  });

  testWidgets('بيانات خاطئة تعرض رسالة ولا تنتقل', (tester) async {
    await pumpLogin(tester);

    await fill(tester, 'shifa@example.com', 'wrong');
    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(find.text('البريد الإلكتروني أو كلمة المرور غير صحيحة'),
        findsOneWidget);
    expect(find.textContaining('route:'), findsNothing);
  });

  testWidgets('حساب مكتمل الملف ينتقل إلى المخزون', (tester) async {
    await pumpLogin(tester);

    await fill(tester, 'shifa@example.com', '123456');
    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(find.text('route:/inventory'), findsOneWidget);
  });

  testWidgets('حساب غير مكتمل الملف ينتقل إلى إعداد الملف', (tester) async {
    await pumpLogin(tester);

    await fill(tester, 'new@example.com', '123456');
    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(find.text('route:/profile-setup'), findsOneWidget);
  });

  testWidgets('نسيت كلمة المرور: بريد فارغ يعرض خطأ ولا يرسل', (tester) async {
    await pumpLogin(tester);

    await tester.tap(find.text('نسيت كلمة المرور؟'));
    await tester.pumpAndSettle();

    expect(find.text('البريد الإلكتروني مطلوب'), findsOneWidget);
    expect(find.textContaining('رابط الاستعادة'), findsNothing);
  });

  testWidgets('نسيت كلمة المرور: بريد صحيح يرسل رابط الاستعادة', (tester) async {
    await pumpLogin(tester);

    await tester.enterText(
        find.byType(TextFormField).at(0), 'shifa@example.com');
    await tester.tap(find.text('نسيت كلمة المرور؟'));
    await tester.pumpAndSettle();

    expect(
      find.text('تم إرسال رابط الاستعادة إلى بريدك الإلكتروني إن كان مسجلاً'),
      findsOneWidget,
    );
  });

  testWidgets('أيقونة العين تُظهر كلمة المرور وتُخفيها', (tester) async {
    await pumpLogin(tester);

    TextField passwordField() =>
        tester.widget<TextField>(find.byType(TextField).at(1));

    expect(passwordField().obscureText, isTrue);

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(passwordField().obscureText, isFalse);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pump();
    expect(passwordField().obscureText, isTrue);
  });

  testWidgets('رابط إنشاء الحساب ينتقل إلى شاشة التسجيل', (tester) async {
    await pumpLogin(tester);

    await tester.tap(find.text('إنشاء حساب صيدلية جديد'));
    await tester.pumpAndSettle();

    expect(find.text('route:/register'), findsOneWidget);
  });

  testWidgets('زر «العودة للصفحة الرئيسية» ينتقل إلى الرئيسية', (tester) async {
    await pumpLogin(tester);

    expect(find.text('العودة للصفحة الرئيسية'), findsOneWidget);
    await tester.tap(find.text('العودة للصفحة الرئيسية'));
    await tester.pumpAndSettle();

    expect(find.text('route:/'), findsOneWidget);
  });
}
