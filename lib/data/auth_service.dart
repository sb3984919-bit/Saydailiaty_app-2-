/// أنواع أخطاء المصادقة (تقابل رموز أخطاء Firebase Authentication).
enum AuthErrorCode { invalidCredentials, emailInUse, weakPassword, other }

/// خطأ مصادقة يحمل رسالة عربية جاهزة للعرض.
class AuthException implements Exception {
  const AuthException(this.message, {this.code = AuthErrorCode.other});

  final String message;
  final AuthErrorCode code;

  @override
  String toString() => message;
}

/// نتيجة الدخول أو التسجيل: هوية الصيدلية، وهل اكتمل ملفها التعريفي.
class AuthResult {
  const AuthResult({required this.pharmacyId, required this.profileComplete});

  final String pharmacyId;
  final bool profileComplete;
}

/// خدمة المصادقة. تُكتب لاحقاً نسخة Firebase Authentication بالواجهة نفسها
/// دون تغيير الشاشات.
abstract class AuthService {
  /// تسجيل الدخول بالبريد وكلمة المرور؛ يرمي [AuthException] عند الفشل.
  Future<AuthResult> signIn({required String email, required String password});

  /// إنشاء حساب صيدلية جديد وحفظ بياناتها (UC-08). يرمي [AuthException] بالرمز
  /// [AuthErrorCode.emailInUse] أو [AuthErrorCode.weakPassword].
  Future<AuthResult> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  });

  /// إرسال رابط استعادة كلمة المرور إلى البريد.
  Future<void> sendPasswordResetEmail(String email);
}
