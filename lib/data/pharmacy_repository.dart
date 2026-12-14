import '../models/pharmacy.dart';

/// مصدر بيانات كيان الصيدلية. تُكتب لاحقاً نسخة Firestore بالواجهة نفسها.
abstract class PharmacyRepository {
  /// الصيدلية بمعرّفها، أو null إن لم توجد.
  Future<Pharmacy?> getPharmacy(String pharmacyId);

  /// حفظ الملف التعريفي (UC-10) وإرجاع الصيدلية بعد التحديث.
  Future<Pharmacy> saveProfile({
    required String pharmacyId,
    required String name,
    required String phone,
    required String address,
    String? workingHours,
    required double latitude,
    required double longitude,
  });
}
