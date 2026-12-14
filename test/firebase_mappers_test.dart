import 'package:cloud_firestore/cloud_firestore.dart' show GeoPoint, Timestamp;
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/data/auth_service.dart';
import 'package:pharmacy_app/data/firebase/firebase_auth_service.dart';
import 'package:pharmacy_app/data/firebase/firestore_mappers.dart';
import 'package:pharmacy_app/data/sample_auth_service.dart';
import 'package:pharmacy_app/data/sample_inventory_repository.dart';
import 'package:pharmacy_app/models/inventory_item.dart';
import 'package:pharmacy_app/models/notification_request.dart';
import 'package:pharmacy_app/services.dart';

void main() {
  final created = DateTime(2026, 11, 22, 12);

  group('PharmacyMapper', () {
    test('يحوّل مستند صيدلية مكتمل', () {
      final p = PharmacyMapper.fromData('uid1', {
        'name': 'صيدلية الشفاء',
        'email': 'shifa@example.com',
        'phone': '0912345601',
        'address': 'حي الختمية',
        'workingHours': '8 صباحاً – 11 مساءً',
        'location': const GeoPoint(15.45, 36.4),
        'createdAt': Timestamp.fromDate(created),
      });
      expect(p.pharmacyId, 'uid1');
      expect(p.name, 'صيدلية الشفاء');
      expect(p.latitude, 15.45);
      expect(p.longitude, 36.4);
      expect(p.createdAt, created);
      expect(p.isProfileComplete, isTrue);
    });

    test('مستند بعد التسجيل فقط (بلا عنوان وموقع) ملفه غير مكتمل', () {
      final data = {
        'name': 'صيدلية جديدة',
        'email': 'new@example.com',
        'phone': '0912345605',
        'createdAt': Timestamp.fromDate(created),
      };
      final p = PharmacyMapper.fromData('uid2', data);
      expect(p.address, isNull);
      expect(p.latitude, isNull);
      expect(p.isProfileComplete, isFalse);
      expect(PharmacyMapper.isProfileComplete(data), isFalse);
    });

    test('اكتمال الملف يتطلب عنواناً وموقعاً معاً', () {
      expect(PharmacyMapper.isProfileComplete(null), isFalse);
      expect(
          PharmacyMapper.isProfileComplete(
              {'address': '  ', 'location': const GeoPoint(1, 2)}),
          isFalse);
      expect(PharmacyMapper.isProfileComplete({'address': 'حي'}), isFalse);
      expect(
          PharmacyMapper.isProfileComplete(
              {'address': 'حي', 'location': const GeoPoint(1, 2)}),
          isTrue);
    });

    test('بيانات حفظ الملف التعريفي تُنظَّف وتحمل GeoPoint', () {
      final d = PharmacyMapper.profileData(
        name: ' صيدلية الأمل ',
        phone: ' 0912345603 ',
        address: ' حي الإمتداد ',
        workingHours: '   ',
        latitude: 15.44,
        longitude: 36.39,
      );
      expect(d['name'], 'صيدلية الأمل');
      expect(d['phone'], '0912345603');
      expect(d['address'], 'حي الإمتداد');
      expect(d['workingHours'], isNull);
      expect(d['location'], const GeoPoint(15.44, 36.39));
    });
  });

  group('InventoryMapper', () {
    test('الذهاب والعودة يحفظ كل الحقول', () {
      final item = InventoryItem(
        itemId: 'i1',
        pharmacyId: 'uid1',
        scientificName: 'باراسيتامول',
        searchKey: 'باراسيتامول',
        tradeName: 'بنادول',
        formStrength: 'أقراص 500 مجم',
        quantity: 24,
        price: 1500,
        updatedAt: created,
      );
      final data = InventoryMapper.toData(item);
      expect(data['tradeKey'], 'بنادول');
      expect(data['updatedAt'], isA<Timestamp>());

      final back = InventoryMapper.fromData('i1', data);
      expect(back.itemId, 'i1');
      expect(back.pharmacyId, 'uid1');
      expect(back.scientificName, 'باراسيتامول');
      expect(back.tradeName, 'بنادول');
      expect(back.formStrength, 'أقراص 500 مجم');
      expect(back.quantity, 24);
      expect(back.price, 1500);
      expect(back.updatedAt, created);
    });

    test('بلا اسم تجاري: tradeKey فارغ، والأرقام الصحيحة تُقرأ كعشرية', () {
      final item = InventoryItem.create(
        pharmacyId: 'uid1',
        scientificName: 'Metformin',
        formStrength: '500 mg',
        quantity: 5,
        price: 10,
      );
      final data = InventoryMapper.toData(item);
      expect(data['tradeName'], isNull);
      expect(data['tradeKey'], isNull);
      expect(data['searchKey'], 'metformin');

      // Firestore قد يعيد السعر int
      final back = InventoryMapper.fromData('x', {...data, 'price': 10});
      expect(back.price, 10.0);
    });
  });

  group('NotificationMapper', () {
    test('يحوّل طلباً أُرسل', () {
      final r = NotificationMapper.fromData('r1', {
        'searchKey': 'اموكسيسيلين',
        'medicineName': 'أموكسيسيلين',
        'fcmToken': 'tok',
        'status': 'sent',
        'matchedPharmacyId': 'uid1',
        'createdAt': Timestamp.fromDate(created),
        'sentAt': Timestamp.fromDate(created.add(const Duration(hours: 1))),
        'title': 'توفر دواء أموكسيسيلين',
        'body': 'نص',
        'isRead': false,
      });
      expect(r.status, RequestStatus.sent);
      expect(r.isSent, isTrue);
      expect(r.matchedPharmacyId, 'uid1');
      expect(r.sentAt, created.add(const Duration(hours: 1)));
      expect(r.isRead, isFalse);
    });

    test('طلب منتظر حديث الكتابة (createdAt لم يثبّته الخادم بعد)', () {
      final r = NotificationMapper.fromData('r2', {
        'searchKey': 'انسولين',
        'medicineName': 'أنسولين',
        'status': 'pending',
      });
      expect(r.isPending, isTrue);
      expect(r.fcmToken, '');
      expect(r.sentAt, isNull);
      expect(r.isRead, isFalse);
    });
  });

  group('رسائل أخطاء Firebase Authentication', () {
    test('الدخول: كل رموز بيانات الدخول الخاطئة تعطي الرمز نفسه', () {
      for (final code in [
        'invalid-credential',
        'wrong-password',
        'user-not-found',
        'invalid-email',
      ]) {
        final e = FirebaseAuthService.signInError(code);
        expect(e.code, AuthErrorCode.invalidCredentials, reason: code);
        expect(e.message, 'البريد الإلكتروني أو كلمة المرور غير صحيحة');
      }
    });

    test('الدخول: أخطاء أخرى', () {
      expect(FirebaseAuthService.signInError('too-many-requests').message,
          contains('محاولات كثيرة'));
      expect(FirebaseAuthService.signInError('network-request-failed').message,
          contains('الإنترنت'));
      expect(FirebaseAuthService.signInError('anything-else').code,
          AuthErrorCode.other);
    });

    test('التسجيل: بريد مكرر وكلمة ضعيفة', () {
      final dup = FirebaseAuthService.registerError('email-already-in-use');
      expect(dup.code, AuthErrorCode.emailInUse);
      expect(dup.message, 'هذا البريد الإلكتروني مسجل مسبقاً');

      final weak = FirebaseAuthService.registerError('weak-password');
      expect(weak.code, AuthErrorCode.weakPassword);

      expect(FirebaseAuthService.registerError('invalid-email').message,
          contains('صيغة البريد'));
      expect(FirebaseAuthService.registerError('x').code, AuthErrorCode.other);
    });
  });

  group('Services', () {
    test('الافتراضي بيانات تجريبية، وFirebase غير مفعّل', () {
      expect(Services.usesFirebase, isFalse);
      expect(Services.auth, isA<SampleAuthService>());
      expect(Services.inventory, isA<SampleInventoryRepository>());
    });
  });
}
