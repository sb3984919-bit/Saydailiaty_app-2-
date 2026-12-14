import 'data/auth_service.dart';
import 'data/availability_matcher.dart';
import 'data/firebase/firebase_auth_service.dart';
import 'data/firebase/firestore_inventory_repository.dart';
import 'data/firebase/firestore_notification_repository.dart';
import 'data/firebase/firestore_pharmacy_repository.dart';
import 'data/inventory_repository.dart';
import 'data/notification_repository.dart';
import 'data/pharmacy_repository.dart';
import 'data/sample_auth_service.dart';
import 'data/sample_availability_matcher.dart';
import 'data/sample_inventory_repository.dart';
import 'data/sample_notification_repository.dart';
import 'data/sample_pharmacy_repository.dart';

/// نقطة التبديل الوحيدة بين البيانات التجريبية (في الذاكرة) وFirebase.
/// الشاشات تأخذ خدماتها من هنا، فلا تتغير عند الانتقال إلى Firebase.
///
/// الافتراضي: بيانات تجريبية. وتستدعي `main` الدالة [useFirebase] بعد نجاح
/// تهيئة Firebase.
class Services {
  Services._();

  static AuthService auth = SampleAuthService.shared;
  static InventoryRepository inventory = SampleInventoryRepository.shared;
  static PharmacyRepository pharmacies = SamplePharmacyRepository.shared;
  static NotificationRepository notifications =
      SampleNotificationRepository.shared;
  static AvailabilityMatcher matcher = SampleAvailabilityMatcher.shared;

  /// هل يعمل التطبيق الآن على Firebase؟
  static bool usesFirebase = false;

  static void useFirebase() {
    final pharmacyRepository = FirestorePharmacyRepository();
    auth = FirebaseAuthService();
    pharmacies = pharmacyRepository;
    inventory = FirestoreInventoryRepository(pharmacies: pharmacyRepository);
    notifications = FirestoreNotificationRepository();
    // مطابقة الإشعارات تتولاها Cloud Function في الخادم، لا التطبيق.
    matcher = const NoopAvailabilityMatcher();
    usesFirebase = true;
  }
}
