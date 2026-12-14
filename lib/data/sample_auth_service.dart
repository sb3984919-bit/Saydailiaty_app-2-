import '../models/pharmacy.dart';
import 'auth_service.dart';
import 'sample_pharmacy_repository.dart';

class _Account {
  const _Account({required this.id, required this.password});

  final String id;
  final String password;
}

/// مصادقة تجريبية في الذاكرة (حسابات خيالية). تُستبدل بـ Firebase Authentication.
/// كلمة مرور الحسابات الجاهزة: 123456. بيانات الصيدلية نفسها في
/// [SamplePharmacyRepository]، فيتغير «اكتمال الملف» تلقائياً بعد حفظه.
class SampleAuthService implements AuthService {
  SampleAuthService({
    this.delay = const Duration(milliseconds: 400),
    SamplePharmacyRepository? pharmacies,
  }) : _pharmacies = pharmacies ?? SamplePharmacyRepository.shared;

  /// نسخة مشتركة يستعملها التطبيق، فيرى الدخول الحسابات التي أنشأها التسجيل.
  static final SampleAuthService shared = SampleAuthService();

  /// تأخير يحاكي زمن الشبكة.
  final Duration delay;

  final SamplePharmacyRepository _pharmacies;

  final Map<String, _Account> _accounts = {
    'shifa@example.com': const _Account(id: 'ph1', password: '123456'),
    'nile@example.com': const _Account(id: 'ph2', password: '123456'),
    'amal@example.com': const _Account(id: 'ph3', password: '123456'),
    'madina@example.com': const _Account(id: 'ph4', password: '123456'),
    // ملف غير مكتمل: لتجربة شاشة إعداد الملف.
    'new@example.com': const _Account(id: 'ph5', password: '123456'),
  };

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) {
      throw const AuthException(
        'البريد الإلكتروني أو كلمة المرور غير صحيحة',
        code: AuthErrorCode.invalidCredentials,
      );
    }
    final pharmacy = await _pharmacies.getPharmacy(account.id);
    return AuthResult(
      pharmacyId: account.id,
      profileComplete: pharmacy?.isProfileComplete ?? false,
    );
  }

  @override
  Future<AuthResult> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    final key = email.trim().toLowerCase();

    if (_accounts.containsKey(key)) {
      throw const AuthException(
        'هذا البريد الإلكتروني مسجل مسبقاً',
        code: AuthErrorCode.emailInUse,
      );
    }
    if (password.length < 6) {
      throw const AuthException(
        'كلمة المرور ضعيفة، يجب ألا تقل عن 6 أحرف',
        code: AuthErrorCode.weakPassword,
      );
    }

    final id = 'ph${_accounts.length + 1}';
    _accounts[key] = _Account(id: id, password: password);
    _pharmacies.addPharmacy(Pharmacy(
      pharmacyId: id,
      name: name.trim(),
      email: key,
      phone: phone.trim(),
      createdAt: DateTime.now(),
    ));
    return AuthResult(pharmacyId: id, profileComplete: false);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await Future<void>.delayed(delay);
  }
}
