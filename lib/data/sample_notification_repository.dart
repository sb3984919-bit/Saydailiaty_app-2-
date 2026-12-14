import '../core/ids.dart';
import '../core/text_utils.dart';
import '../models/inventory_item.dart';
import '../models/notification_request.dart';
import 'notification_repository.dart';

/// طلبات إشعار تجريبية في الذاكرة (خيالية). تُستبدل بـ Firestore وFCM.
class SampleNotificationRepository implements NotificationRepository {
  SampleNotificationRepository({DateTime Function()? clock})
      : _clock = clock ?? DateTime.now {
    _seed();
  }

  /// نسخة مشتركة يستعملها التطبيق: ما يطلبه المريض تراه مطابقة المخزون،
  /// وما تُرسله المطابقة تراه شاشة الإشعارات.
  static final SampleNotificationRepository shared =
      SampleNotificationRepository();

  /// رمز جهاز تجريبي بدل رمز FCM الحقيقي.
  static const deviceToken = 'sample-device-token';

  final DateTime Function() _clock;
  final List<NotificationRequest> _requests = [];

  void _seed() {
    final now = _clock();

    NotificationRequest pending(String id, String name, Duration ago) =>
        NotificationRequest(
          requestId: id,
          searchKey: normalizeKey(name),
          medicineName: name,
          fcmToken: deviceToken,
          status: RequestStatus.pending,
          createdAt: now.subtract(ago),
        );

    NotificationRequest sent(String id, String name, String pharmacyId,
            String title, String body, Duration ago,
            {bool read = true}) =>
        NotificationRequest(
          requestId: id,
          searchKey: normalizeKey(name),
          medicineName: name,
          fcmToken: deviceToken,
          status: RequestStatus.sent,
          matchedPharmacyId: pharmacyId,
          createdAt: now.subtract(ago + const Duration(days: 1)),
          sentAt: now.subtract(ago),
          title: title,
          body: body,
          isRead: read,
        );

    _requests.addAll([
      // قيد المتابعة
      pending('r1', 'أموكسيسيلين 500 مجم', const Duration(days: 2)),
      pending('r2', 'أنسولين', const Duration(days: 1)),
      // إشعارات واردة (كما في تصميم الشاشة)
      sent('r3', 'أموكسيسيلين', 'ph1', 'توفر دواء أموكسيسيلين',
          'أصبح متوفراً في صيدلية الشفاء – 12 علبة', const Duration(hours: 2),
          read: false),
      sent('r4', 'أنسولين', 'ph2', 'تحديث كمية أنسولين',
          'عادت الكمية للتوفر في صيدلية النيل', const Duration(days: 1)),
      sent('r5', 'أموكسيسيلين', 'ph3', 'توفر دواء أموكسيسيلين',
          'أصبح متوفراً في صيدلية الأمل – 5 علب', const Duration(days: 3)),
    ]);
  }

  int _indexOf(String id) => _requests.indexWhere((r) => r.requestId == id);

  @override
  Future<List<NotificationRequest>> listPending() async {
    final list = _requests.where((r) => r.isPending).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<List<NotificationRequest>> listReceived() async {
    final list = _requests.where((r) => r.isSent).toList();
    list.sort((a, b) => b.sentAt!.compareTo(a.sentAt!));
    return list;
  }

  @override
  Future<NotificationRequest> createRequest(String medicineName) async {
    final name = medicineName.trim();
    final key = normalizeKey(name);
    for (final r in _requests) {
      if (r.isPending && r.searchKey == key) return r;
    }
    final request = NotificationRequest(
      requestId: newId(),
      searchKey: key,
      medicineName: name,
      fcmToken: deviceToken,
      status: RequestStatus.pending,
      createdAt: _clock(),
    );
    _requests.add(request);
    return request;
  }

  @override
  Future<void> cancel(String requestId) async {
    final i = _indexOf(requestId);
    if (i < 0 || !_requests[i].isPending) return;
    _requests[i] = _requests[i].copyWith(status: RequestStatus.cancelled);
  }

  @override
  Future<void> markRead(String requestId) async {
    final i = _indexOf(requestId);
    if (i < 0) return;
    _requests[i] = _requests[i].copyWith(isRead: true);
  }

  @override
  Future<List<NotificationRequest>> pendingMatching(InventoryItem item) async =>
      _requests
          .where((r) => r.isPending && item.matchesQuery(r.medicineName))
          .toList();

  @override
  Future<void> markSent(
    String requestId, {
    required String pharmacyId,
    required String title,
    required String body,
  }) async {
    final i = _indexOf(requestId);
    if (i < 0) return;
    _requests[i] = _requests[i].copyWith(
      status: RequestStatus.sent,
      matchedPharmacyId: pharmacyId,
      sentAt: _clock(),
      title: title,
      body: body,
      isRead: false,
    );
  }
}
