enum RequestStatus { pending, sent, cancelled }

/// كيان طلب الإشعار (NotificationRequest) — جدول 3-15 في التحليل.
/// الطلب «قيد الانتظار» يظهر في «أدوية قيد المتابعة»، وبعد إرسال الإشعار
/// يصبح «أُرسل» ويظهر في «آخر الإشعارات».
///
/// حقول زائدة على جدول التحليل تحتاجها شاشة الإشعارات:
/// [title] و[body] (نص الإشعار المرسل) و[isRead] (علامة غير مقروء).
class NotificationRequest {
  const NotificationRequest({
    required this.requestId,
    required this.searchKey,
    required this.medicineName,
    required this.fcmToken,
    required this.status,
    this.matchedPharmacyId,
    required this.createdAt,
    this.sentAt,
    this.title,
    this.body,
    this.isRead = false,
  });

  final String requestId;

  /// الاسم العلمي الموحّد للدواء المطلوب.
  final String searchKey;

  /// اسم الدواء كما كتبه المستخدم.
  final String medicineName;

  /// رمز جهاز المستخدم لإرسال الإشعار عبر FCM.
  final String fcmToken;
  final RequestStatus status;

  /// الصيدلية التي توفر لديها الدواء وأُرسل الإشعار بسببها.
  final String? matchedPharmacyId;
  final DateTime createdAt;
  final DateTime? sentAt;

  final String? title;
  final String? body;
  final bool isRead;

  bool get isPending => status == RequestStatus.pending;
  bool get isSent => status == RequestStatus.sent;

  NotificationRequest copyWith({
    RequestStatus? status,
    String? matchedPharmacyId,
    DateTime? sentAt,
    String? title,
    String? body,
    bool? isRead,
  }) {
    return NotificationRequest(
      requestId: requestId,
      searchKey: searchKey,
      medicineName: medicineName,
      fcmToken: fcmToken,
      status: status ?? this.status,
      matchedPharmacyId: matchedPharmacyId ?? this.matchedPharmacyId,
      createdAt: createdAt,
      sentAt: sentAt ?? this.sentAt,
      title: title ?? this.title,
      body: body ?? this.body,
      isRead: isRead ?? this.isRead,
    );
  }
}
