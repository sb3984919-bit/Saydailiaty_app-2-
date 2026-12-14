/// كيان الصيدلية (Pharmacy) — جدول 3-13 في التحليل.
/// يُنشأ عند التسجيل بالاسم والهاتف والبريد، ثم يكتمل بالعنوان والموقع
/// عند إعداد الملف التعريفي.
class Pharmacy {
  const Pharmacy({
    required this.pharmacyId,
    required this.name,
    required this.email,
    required this.phone,
    this.address,
    this.workingHours,
    this.latitude,
    this.longitude,
    required this.createdAt,
  });

  final String pharmacyId;
  final String name;
  final String email;
  final String phone;

  /// إلزامي لاكتمال الملف (حتى 120 حرفاً).
  final String? address;

  /// اختياري، مثل: 8 صباحاً – 11 مساءً.
  final String? workingHours;

  /// موقع الصيدلية (location: GeoPoint في التحليل)، إلزامي لاكتمال الملف.
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;

  /// هل اكتمل الملف التعريفي (العنوان والموقع موجودان)؟
  bool get isProfileComplete =>
      (address?.trim().isNotEmpty ?? false) &&
      latitude != null &&
      longitude != null;
}
