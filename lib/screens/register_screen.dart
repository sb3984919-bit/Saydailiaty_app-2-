import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_routes.dart';
import '../core/validators.dart';
import '../data/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/dark_button.dart';
import '../widgets/labeled_text_field.dart';
import '../widgets/link_button.dart';
import '../widgets/page_app_bar.dart';
import '../services.dart';

/// الشاشة 7 — إنشاء حساب صيدلية.
/// - يتحقق من اكتمال الحقول وتطابق كلمتي المرور.
/// - «إنشاء الحساب» ← شاشة الملف التعريفي.
/// - تظهر رسائل خطأ عند تكرار البريد أو ضعف كلمة المرور.
class RegisterScreen extends StatefulWidget {
  RegisterScreen({super.key, AuthService? authService})
      : authService = authService ?? Services.auth;

  final AuthService authService;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _emailKey = GlobalKey<FormFieldState<String>>();
  final _passwordKey = GlobalKey<FormFieldState<String>>();

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  // أخطاء قادمة من الخدمة، تُعرض تحت الحقل المعني.
  String? _emailError;
  String? _passwordError;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    _emailError = null;
    _passwordError = null;
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);

    try {
      final result = await widget.authService.register(
        name: _name.text,
        phone: _phone.text,
        email: _email.text,
        password: _password.text,
      );
      if (!mounted) return;
      // نُبقي الرئيسية أسفل الشاشة الجديدة ونزيل شاشة التسجيل.
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.profileSetup,
        (r) => r.settings.name == AppRoutes.home,
        arguments: result,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      if (e.code == AuthErrorCode.emailInUse) {
        _emailError = e.message;
        _emailKey.currentState?.validate();
      } else if (e.code == AuthErrorCode.weakPassword) {
        _passwordError = e.message;
        _passwordKey.currentState?.validate();
      } else {
        showAppSnackBar(context, e.message);
      }
    } catch (_) {
      if (mounted) showAppSnackBar(context, 'حدث خطأ غير متوقع، حاول مرة أخرى');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const PageAppBar(title: 'إنشاء حساب صيدلية'),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: EdgeInsets.fromLTRB(24, 22.8, 24, 32 + bottomInset),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LabeledTextField(
                      label: 'اسم الصيدلية',
                      controller: _name,
                      hint: 'مثال: صيدلية الشفاء',
                      icon: Icons.person_outline,
                      maxLength: 60,
                      textInputAction: TextInputAction.next,
                      validator: Validators.pharmacyName,
                    ),
                    const SizedBox(height: 12),
                    LabeledTextField(
                      label: 'رقم الهاتف',
                      controller: _phone,
                      hint: '09XXXXXXXX',
                      icon: Icons.smartphone,
                      iconColor: AppColors.teal,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textInputAction: TextInputAction.next,
                      validator: Validators.phone,
                    ),
                    const SizedBox(height: 12),
                    LabeledTextField(
                      label: 'البريد الإلكتروني',
                      controller: _email,
                      fieldKey: _emailKey,
                      hint: 'example@mail.com',
                      icon: Icons.mail_outline,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      validator: (v) => Validators.email(v) ?? _emailError,
                      onChanged: (_) {
                        if (_emailError != null) {
                          _emailError = null;
                          _emailKey.currentState?.validate();
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    LabeledTextField(
                      label: 'كلمة المرور',
                      controller: _password,
                      fieldKey: _passwordKey,
                      hint: '6 أحرف على الأقل',
                      icon: Icons.lock,
                      obscureText: true,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                      validator: (v) =>
                          Validators.newPassword(v) ?? _passwordError,
                      onChanged: (_) {
                        if (_passwordError != null) {
                          _passwordError = null;
                          _passwordKey.currentState?.validate();
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    LabeledTextField(
                      label: 'تأكيد كلمة المرور',
                      controller: _confirm,
                      hint: 'أعد كتابة كلمة المرور',
                      icon: Icons.lock,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      onSubmitted: _submit,
                      validator:
                          Validators.confirmPassword(() => _password.text),
                    ),
                    const SizedBox(height: 54),
                    DarkButton(
                      label: 'إنشاء الحساب',
                      busy: _busy,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'لديك حساب بالفعل؟',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 14,
                          height: 1.4),
                    ),
                    const SizedBox(height: 2.5),
                    Center(
                      child: LinkButton(
                        label: 'تسجيل الدخول',
                        onPressed: () => Navigator.pushReplacementNamed(
                            context, AppRoutes.login),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
