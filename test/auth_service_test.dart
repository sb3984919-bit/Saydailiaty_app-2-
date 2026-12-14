import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/data/auth_service.dart';
import 'package:pharmacy_app/data/sample_auth_service.dart';
import 'package:pharmacy_app/data/sample_pharmacy_repository.dart';

void main() {
  late SampleAuthService service;

  setUp(() => service = SampleAuthService(delay: Duration.zero));

  test('الدخول بحساب جاهز', () async {
    final r =
        await service.signIn(email: 'Shifa@Example.com ', password: '123456');
    expect(r.pharmacyId, 'ph1');
    expect(r.profileComplete, isTrue);
  });

  test('كلمة مرور خاطئة تعطي خطأ بيانات الدخول', () async {
    expect(
      () => service.signIn(email: 'shifa@example.com', password: 'x'),
      throwsA(isA<AuthException>().having(
          (e) => e.code, 'code', AuthErrorCode.invalidCredentials)),
    );
  });

  test('التسجيل ينشئ حساباً بملف غير مكتمل', () async {
    final r = await service.register(
      name: 'صيدلية الرحمة',
      phone: '0911112222',
      email: 'rahma@example.com',
      password: 'secret1',
    );
    expect(r.profileComplete, isFalse);

    final login =
        await service.signIn(email: 'rahma@example.com', password: 'secret1');
    expect(login.pharmacyId, r.pharmacyId);
  });

  test('تكرار البريد يعطي emailInUse (بغض النظر عن حالة الأحرف)', () async {
    expect(
      () => service.register(
        name: 'صيدلية',
        phone: '0911112222',
        email: 'SHIFA@example.com',
        password: 'secret1',
      ),
      throwsA(isA<AuthException>()
          .having((e) => e.code, 'code', AuthErrorCode.emailInUse)),
    );
  });

  test('كلمة المرور الضعيفة تعطي weakPassword', () async {
    expect(
      () => service.register(
        name: 'صيدلية',
        phone: '0911112222',
        email: 'weak@example.com',
        password: '123',
      ),
      throwsA(isA<AuthException>()
          .having((e) => e.code, 'code', AuthErrorCode.weakPassword)),
    );
  });

  test('حفظ الملف التعريفي يجعل الدخول التالي مكتملاً', () async {
    final repo = SamplePharmacyRepository(delay: Duration.zero);
    final auth = SampleAuthService(delay: Duration.zero, pharmacies: repo);

    final before =
        await auth.signIn(email: 'new@example.com', password: '123456');
    expect(before.profileComplete, isFalse);

    await repo.saveProfile(
      pharmacyId: before.pharmacyId,
      name: 'صيدلية جديدة',
      phone: '0912345605',
      address: 'حي الختمية',
      latitude: 15.45,
      longitude: 36.4,
    );

    final after =
        await auth.signIn(email: 'new@example.com', password: '123456');
    expect(after.profileComplete, isTrue);
  });

  test('الحساب المسجل حديثاً يظهر في مستودع الصيدليات بملف غير مكتمل',
      () async {
    final repo = SamplePharmacyRepository(delay: Duration.zero);
    final auth = SampleAuthService(delay: Duration.zero, pharmacies: repo);

    final r = await auth.register(
      name: 'صيدلية الرحمة',
      phone: '0911112222',
      email: 'rahma@example.com',
      password: 'secret1',
    );

    final p = await repo.getPharmacy(r.pharmacyId);
    expect(p!.name, 'صيدلية الرحمة');
    expect(p.phone, '0911112222');
    expect(p.isProfileComplete, isFalse);
  });
}
