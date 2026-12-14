import 'package:cloud_firestore/cloud_firestore.dart'
    show CollectionReference, FirebaseFirestore, SetOptions;

import '../../models/pharmacy.dart';
import '../pharmacy_repository.dart';
import 'firestore_mappers.dart';

/// مستودع الصيدلية فوق Firestore: `pharmacies/{uid}`.
class FirestorePharmacyRepository implements PharmacyRepository {
  FirestorePharmacyRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('pharmacies');

  @override
  Future<Pharmacy?> getPharmacy(String pharmacyId) async {
    if (pharmacyId.isEmpty) return null;
    final doc = await _col.doc(pharmacyId).get();
    final data = doc.data();
    return data == null ? null : PharmacyMapper.fromData(doc.id, data);
  }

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
    await _col.doc(pharmacyId).set(
          PharmacyMapper.profileData(
            name: name,
            phone: phone,
            address: address,
            workingHours: workingHours,
            latitude: latitude,
            longitude: longitude,
          ),
          SetOptions(merge: true),
        );
    final saved = await getPharmacy(pharmacyId);
    if (saved == null) throw StateError('الصيدلية غير موجودة');
    return saved;
  }
}
