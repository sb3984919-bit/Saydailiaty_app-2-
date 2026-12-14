import 'package:cloud_firestore/cloud_firestore.dart'
    show CollectionReference, FieldValue, FirebaseFirestore;
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:firebase_messaging/firebase_messaging.dart'
    show FirebaseMessaging;

import '../../core/text_utils.dart';
import '../../models/inventory_item.dart';
import '../../models/notification_request.dart';
import '../notification_repository.dart';
import 'firestore_mappers.dart';

/// مستودع طلبات الإشعار فوق Firestore: `notification_requests/{id}`.
/// المريض بلا حساب، فنستعمل المصادقة المجهولة لتحمل كل جهاز هوية (uid)
/// تربط بها قواعد الأمان طلباته. المطابقة والإرسال تتولاهما Cloud Function.
class FirestoreNotificationRepository implements NotificationRepository {
  FirestoreNotificationRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('notification_requests');

  Future<String> _uid() async {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser ?? (await auth.signInAnonymously()).user;
    return user!.uid;
  }

  Future<String> _token() async {
    try {
      return await FirebaseMessaging.instance.getToken() ?? '';
    } catch (_) {
      return '';
    }
  }

  Future<List<NotificationRequest>> _byStatus(String status) async {
    final uid = await _uid();
    final snap = await _col
        .where('ownerUid', isEqualTo: uid)
        .where('status', isEqualTo: status)
        .get();
    return [
      for (final d in snap.docs) NotificationMapper.fromData(d.id, d.data()),
    ];
  }

  @override
  Future<List<NotificationRequest>> listPending() async {
    final list = await _byStatus('pending');
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<List<NotificationRequest>> listReceived() async {
    final list = await _byStatus('sent');
    list.sort((a, b) => (b.sentAt ?? b.createdAt).compareTo(a.sentAt ?? a.createdAt));
    return list;
  }

  @override
  Future<NotificationRequest> createRequest(String medicineName) async {
    final uid = await _uid();
    final name = medicineName.trim();
    final key = normalizeKey(name);

    // لا نكرر طلباً منتظراً للدواء نفسه.
    final existing = await _col
        .where('ownerUid', isEqualTo: uid)
        .where('status', isEqualTo: 'pending')
        .where('searchKey', isEqualTo: key)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) {
      final d = existing.docs.first;
      return NotificationMapper.fromData(d.id, d.data());
    }

    final ref = _col.doc();
    await ref.set({
      'ownerUid': uid,
      'fcmToken': await _token(),
      'searchKey': key,
      'medicineName': name,
      'status': 'pending',
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    final saved = await ref.get();
    return NotificationMapper.fromData(saved.id, saved.data()!);
  }

  @override
  Future<void> cancel(String requestId) =>
      _col.doc(requestId).update({'status': 'cancelled'});

  @override
  Future<void> markRead(String requestId) =>
      _col.doc(requestId).update({'isRead': true});

  // المطابقة والإرسال في الخادم (Cloud Function) وليس في التطبيق:
  @override
  Future<List<NotificationRequest>> pendingMatching(InventoryItem item) =>
      throw UnsupportedError('المطابقة تتولاها Cloud Function في الخادم');

  @override
  Future<void> markSent(
    String requestId, {
    required String pharmacyId,
    required String title,
    required String body,
  }) =>
      throw UnsupportedError('الإرسال تتولاه Cloud Function في الخادم');
}
