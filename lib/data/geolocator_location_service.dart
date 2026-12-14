import 'package:geolocator/geolocator.dart';

import 'location_service.dart';

/// قراءة الموقع الفعلي عبر حزمة geolocator (تطلب إذن الموقع من المستخدم).
class GeolocatorLocationService implements LocationService {
  @override
  Future<GeoPoint> getCurrentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException(
        'خدمة الموقع (GPS) متوقفة، فعّلها من إعدادات الهاتف',
        LocationErrorCode.serviceDisabled,
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException(
        'لم يتم السماح بالوصول إلى الموقع',
        LocationErrorCode.permissionDenied,
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        'إذن الموقع مرفوض نهائياً، فعّله من إعدادات التطبيق',
        LocationErrorCode.permissionDeniedForever,
      );
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return GeoPoint(position.latitude, position.longitude);
    } catch (_) {
      throw const LocationException(
        'تعذر تحديد موقعك، حاول مرة أخرى',
        LocationErrorCode.unavailable,
      );
    }
  }
}
