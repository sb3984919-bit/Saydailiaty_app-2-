import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_routes.dart';
import '../core/validators.dart';
import '../data/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/app_logo.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/curved_header.dart';
import '../widgets/dark_button.dart';
import '../widgets/labeled_text_field.dart';
import '../widgets/link_button.dart';
import '../services.dart';

/// الشاشة 6 — تسجيل دخول الصيدلية.
/// - «تسجيل الدخول» ← المخزون، أو الملف التعريفي إن لم يكتمل.
/// - «نسيت كلمة المرور؟» ← إرسال رابط الاستعادة للبريد.
/// - «إنشاء حساب صيدلية جديد» ← شاشة إنشاء الحساب.
class LoginScreen extends StatefulWidget {
  LoginScreen({super.key, AuthService? authService})
      : authService = authService ?? Services.auth;

  final AuthService authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _emailKey = GlobalKey<FormFieldState<String>>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _hidden = true;
  bool _busy = false;
  bool _sending = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_busy) return;
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);

    try {
      final result = await widget.authService
          .signIn(email: _email.text, password: _password.text);
      if (!mounted) return;
      final route =
          result.profileComplete ? AppRoutes.inventory : AppRoutes.profileSetup;
      // نُبقي الرئيسية أسفل الشاشة الجديدة ونزيل شاشة الدخول.
      Navigator.pushNamedAndRemoveUntil(
        context,
        route,
        (r) => r.settings.name == AppRoutes.home,
        arguments: result,
      );
    } on AuthException catch (e) {
      if (mounted) showAppSnackBar(context, e.message);
    } catch (_) {
      if (mounted) showAppSnackBar(context, 'حدث خطأ غير متوقع، حاول مرة أخرى');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgotPassword() async {
    if (_sending) return;
    // يظهر خطأ البريد تحت الحقل إن كان فارغاً أو غير صحيح.
    if (!(_emailKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() => _sending = true);

    try {
      await widget.authService.sendPasswordResetEmail(_email.text);
      if (mounted) {
        showAppSnackBar(
            context, 'تم إرسال رابط الاستعادة إلى بريدك الإلكتروني إن كان مسجلاً');
      }
    } catch (_) {
      if (mounted) {
        showAppSnackBar(context, 'تعذر إرسال رابط الاستعادة، حاول مرة أخرى');
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: Colors.white,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light
            .copyWith(statusBarColor: Colors.transparent),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            children: [
              CurvedHeader(
                height: 197,
                curveDepth: 47,
                child: const Column(
                  children: [
                    SizedBox(height: 35),
                    AppLogo(size: 56),
                    SizedBox(height: 7),
                    Text(
                      'صيدليتي',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 25),
                        const Text(
                          'تسجيل دخول الصيدلية',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textDark,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'أدخل بياناتك للوصول إلى إدارة المخزون',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                              height: 1.4),
                        ),
                        const SizedBox(height: 19.5),
                        LabeledTextField(
                          label: 'البريد الإلكتروني',
                          controller: _email,
                          fieldKey: _emailKey,
                          hint: 'pharmacy@example.com',
                          icon: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          validator: Validators.email,
                        ),
                        const SizedBox(height: 17),
                        LabeledTextField(
                          label: 'كلمة المرور',
                          controller: _password,
                          hint: '••••••••',
                          icon: Icons.lock,
                          obscureText: _hidden,
                          textInputAction: TextInputAction.done,
                          onSubmitted: _signIn,
                          autofillHints: const [AutofillHints.password],
                          validator: Validators.passwordRequired,
                          suffix: Semantics(
                            button: true,
                            label: _hidden
                                ? 'إظهار كلمة المرور'
                                : 'إخفاء كلمة المرور',
                            child: InkResponse(
                              onTap: () => setState(() => _hidden = !_hidden),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 4),
                                child: Icon(
                                  _hidden
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 22,
                                  color: AppColors.fieldIcon,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 11.5),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: LinkButton(
                            label: 'نسيت كلمة المرور؟',
                            onPressed: _forgotPassword,
                          ),
                        ),
                        const SizedBox(height: 26),
                        DarkButton(
                          label: 'تسجيل الدخول',
                          busy: _busy,
                          onPressed: _signIn,
                        ),
                        const SizedBox(height: 12),
                        DarkButton(
                          label: 'العودة للصفحة الرئيسية',
                          color: AppColors.teal,
                          onPressed: () => Navigator.pushNamedAndRemoveUntil(
                            context,
                            AppRoutes.home,
                            (route) => false,
                          ),
                        ),
                        const SizedBox(height: 42),
                        const Text(
                          'ليس لديك حساب؟',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 14,
                              height: 1.4),
                        ),
                        Center(
                          child: LinkButton(
                            label: 'إنشاء حساب صيدلية جديد',
                            onPressed: () => Navigator.pushReplacementNamed(
                                context, AppRoutes.register),
                          ),
                        ),
                        SizedBox(height: 32 + bottomInset),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
