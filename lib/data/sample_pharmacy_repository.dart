import '../core/text_utils.dart';
import '../models/pharmacy.dart';
import 'pharmacy_repository.dart';

/// بيانات الصيدليات التجريبية في الذاكرة (خيالية). تُستبدل بقاعدة البيانات لاحقاً.
class SamplePharmacyRepository implements PharmacyRepository {
  SamplePharmacyRepository({this.delay = const Duration(milliseconds: 300)}) {
    for (final p in _seed()) {
      _pharmacies[p.pharmacyId] = p;
    }
  }

  /// نسخة مشتركة يستعملها التطبيق: الدخول والتسجيل والبحث والملف التعريفي
  /// كلها ترى الصيدليات نفسها.
  static final SamplePharmacyRepository shared = SamplePharmacyRepository();

  /// تأخير الحفظ يحاكي زمن الشبكة.
  final Duration delay;

  final Map<String, Pharmacy> _pharmacies = {};

  static List<Pharmacy> _seed() {
    final created = DateTime(2026, 1, 1);
    return [
      Pharmacy(
        pharmacyId: 'ph1',
        name: 'صيدلية الشفاء',
        email: 'shifa@example.com',
        phone: '0912345601',
        address: 'حي الختمية – شارع السوق',
        workingHours: '8 صباحاً – 11 مساءً',
        latitude: 15.4510,
        longitude: 36.4000,
        createdAt: created,
      ),
      Pharmacy(
        pharmacyId: 'ph2',
        name: 'صيدلية النيل',
        email: 'nile@example.com',
        phone: '0912345602',
        address: 'حي ود الحليو – قرب المستشفى',
        workingHours: '9 صباحاً – 10 مساءً',
        latitude: 15.4560,
        longitude: 36.4120,
        createdAt: created,
      ),
      Pharmacy(
        pharmacyId: 'ph3',
        name: 'صيدلية الأمل',
        email: 'amal@example.com',
        phone: '0912345603',
        address: 'حي الإمتداد – الشارع الرئيسي',
        workingHours: '24 ساعة',
        latitude: 15.4440,
        longitude: 36.3920,
        createdAt: created,
      ),
      Pharmacy(
        pharmacyId: 'ph4',
        name: 'صيدلية المدينة',
        email: 'madina@example.com',
        phone: '0912345604',
        address: 'وسط المدينة – السوق الكبير',
        workingHours: '8 صباحاً – 9 مساءً',
        latitude: 15.4600,
        longitude: 36.3880,
        createdAt: created,
      ),
      // ملف غير مكتمل (بلا عنوان وموقع): لتجربة شاشة إعداد الملف.
      Pharmacy(
        pharmacyId: 'ph5',
        name: 'صيدلية جديدة',
        email: 'new@example.com',
        phone: '0912345605',
        createdAt: created,
      ),
    ];
  }

  /// يُستعمل عند إنشاء حساب جديد (في Firebase تكتبه خدمة التسجيل نفسها).
  void addPharmacy(Pharmacy pharmacy) {
    _pharmacies[pharmacy.pharmacyId] = pharmacy;
  }

  @override
  Future<Pharmacy?> getPharmacy(String pharmacyId) async =>
      _pharmacies[pharmacyId];

  @override
  Future<Pharmacy> saveProfile({
    required String pharmacyId,
    required String name,
    required String phone,
    required String address,
    String? workingHours,
    required double latitude,
    required double longitude,
  }) async {
    await Future<void>.delayed(delay);
    final old = _pharmacies[pharmacyId];
    if (old == null) throw Exception('الصيدلية غير موجودة: $pharmacyId');

    final updated = Pharmacy(
      pharmacyId: old.pharmacyId,
      email: old.email,
      createdAt: old.createdAt,
      name: name.trim(),
      phone: phone.trim(),
      address: address.trim(),
      workingHours: blankToNull(workingHours),
      latitude: latitude,
      longitude: longitude,
    );
    _pharmacies[pharmacyId] = updated;
    return updated;
  }
}
