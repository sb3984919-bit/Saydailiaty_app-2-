import 'package:cloud_firestore/cloud_firestore.dart'
    show GeoPoint, Timestamp;

import '../../core/text_utils.dart';
import '../../models/inventory_item.dart';
import '../../models/notification_request.dart';
import '../../models/pharmacy.dart';

DateTime? _date(Object? value) => value is Timestamp ? value.toDate() : null;

/// تحويل مستند الصيدلية (`pharmacies/{uid}`) إلى كيان وبالعكس.
class PharmacyMapper {
  static Pharmacy fromData(String id, Map<String, dynamic> d) {
    final geo = d['location'];
    return Pharmacy(
      pharmacyId: id,
      name: (d['name'] as String?) ?? '',
      email: (d['email'] as String?) ?? '',
      phone: (d['phone'] as String?) ?? '',
      address: d['address'] as String?,
      workingHours: d['workingHours'] as String?,
      latitude: geo is GeoPoint ? geo.latitude : null,
      longitude: geo is GeoPoint ? geo.longitude : null,
      createdAt: _date(d['createdAt']) ?? DateTime.now(),
    );
  }

  /// حقول الملف التعريفي التي تُكتب عند حفظه.
  static Map<String, dynamic> profileData({
    required String name,
    required String phone,
    required String address,
    String? workingHours,
    required double latitude,
    required double longitude,
  }) =>
      {
        'name': name.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'workingHours': blankToNull(workingHours),
        'location': GeoPoint(latitude, longitude),
      };

  /// اكتمال الملف: عنوان غير فارغ وموقع محدد.
  static bool isProfileComplete(Map<String, dynamic>? d) =>
      d != null &&
      blankToNull(d['address'] as String?) != null &&
      d['location'] is GeoPoint;
}

/// تحويل مستند الصنف (`inventory_items/{id}`) إلى كيان وبالعكس.
class InventoryMapper {
  static InventoryItem fromData(String id, Map<String, dynamic> d) {
    return InventoryItem(
      itemId: id,
      pharmacyId: d['pharmacyId'] as String,
      scientificName: d['scientificName'] as String,
      searchKey: d['searchKey'] as String,
      tradeName: d['tradeName'] as String?,
      formStrength: d['formStrength'] as String,
      quantity: (d['quantity'] as num).toInt(),
      price: (d['price'] as num).toDouble(),
      updatedAt: _date(d['updatedAt']) ?? DateTime.now(),
    );
  }

  /// `tradeKey` للبحث بالاسم التجاري بالبادئة مثل `searchKey` للعلمي.
  static Map<String, dynamic> toData(InventoryItem i) => {
        'pharmacyId': i.pharmacyId,
        'scientificName': i.scientificName,
        'searchKey': i.searchKey,
        'tradeName': i.tradeName,
        'tradeKey': i.tradeName == null ? null : normalizeKey(i.tradeName!),
        'formStrength': i.formStrength,
        'quantity': i.quantity,
        'price': i.price,
        'updatedAt': Timestamp.fromDate(i.updatedAt),
      };
}

/// تحويل مستند طلب الإشعار (`notification_requests/{id}`) إلى كيان.
class NotificationMapper {
  static NotificationRequest fromData(String id, Map<String, dynamic> d) {
    return NotificationRequest(
      requestId: id,
      searchKey: d['searchKey'] as String,
      medicineName: d['medicineName'] as String,
      fcmToken: (d['fcmToken'] as String?) ?? '',
      status: RequestStatus.values.byName((d['status'] as String?) ?? 'pending'),
      matchedPharmacyId: d['matchedPharmacyId'] as String?,
      createdAt: _date(d['createdAt']) ?? DateTime.now(),
      sentAt: _date(d['sentAt']),
      title: d['title'] as String?,
      body: d['body'] as String?,
      isRead: (d['isRead'] as bool?) ?? false,
    );
  }
}
