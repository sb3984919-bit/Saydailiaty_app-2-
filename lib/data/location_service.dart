/// نقطة جغرافية (خط العرض وخط الطول).
class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

enum LocationErrorCode {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  unavailable,
}

/// خطأ في تحديد الموقع يحمل رسالة عربية جاهزة للعرض.
class LocationException implements Exception {
  const LocationException(this.message, this.code);

  final String message;
  final LocationErrorCode code;

  @override
  String toString() => message;
}

/// قراءة موقع الجهاز (GPS) بعد موافقة المستخدم.
abstract class LocationService {
  /// يرمي [LocationException] إن تعذرت القراءة أو رُفض الإذن.
  Future<GeoPoint> getCurrentLocation();
}
