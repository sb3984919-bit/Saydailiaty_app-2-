import '../models/inventory_item.dart';
import '../models/notification_request.dart';

/// مصدر بيانات طلبات الإشعار (كيان NotificationRequest) لجهاز المستخدم.
/// تُكتب لاحقاً نسخة Firestore (`notification_requests`) بالواجهة نفسها،
/// ويتولى الإرسال Cloud Functions وFCM.
abstract class NotificationRepository {
  /// الأدوية قيد المتابعة: الطلبات المنتظرة، الأحدث أولاً.
  Future<List<NotificationRequest>> listPending();

  /// الإشعارات الواردة: الطلبات التي أُرسل إشعارها، الأحدث أولاً.
  Future<List<NotificationRequest>> listReceived();

  /// تسجيل طلب متابعة جديد (UC-06). إن كان الدواء قيد المتابعة بالفعل
  /// يعيد الطلب القائم دون تكرار.
  Future<NotificationRequest> createRequest(String medicineName);

  /// إلغاء المتابعة (يصبح الطلب «أُلغي»).
  Future<void> cancel(String requestId);

  /// وضع علامة «مقروء» على إشعار وارد.
  Future<void> markRead(String requestId);

  /// الطلبات المنتظرة المطابقة لصنف (من كل الأجهزة)، تستعملها مطابقة التوفر.
  Future<List<NotificationRequest>> pendingMatching(InventoryItem item);

  /// تسجيل أن الإشعار أُرسل بسبب توفر الدواء في صيدلية معينة.
  Future<void> markSent(
    String requestId, {
    required String pharmacyId,
    required String title,
    required String body,
  });
}
