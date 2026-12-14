import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseFirestore;
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:firebase_messaging/firebase_messaging.dart'
    show FirebaseMessaging;
import 'package:flutter/material.dart';

import '../../app_routes.dart';

/// استقبال إشعارات FCM وفتح شاشة الإشعارات عند الضغط عليها.
/// - التطبيق في الخلفية أو مغلق: يعرض النظام الإشعار، والضغط عليه يفتح الشاشة 5.
/// - التطبيق مفتوح: تظهر رسالة داخلية بزر «عرض».
class MessagingService {
  MessagingService({required this.navigatorKey, required this.messengerKey});

  final GlobalKey<NavigatorState> navigatorKey;
  final GlobalKey<ScaffoldMessengerState> messengerKey;

  Future<void> init() async {
    final messaging = FirebaseMessaging.instance;

    // إذن الإشعارات (نافذة موافقة في Android 13 فما فوق).
    await messaging.requestPermission();

    // الضغط على إشعار والتطبيق في الخلفية.
    FirebaseMessaging.onMessageOpenedApp.listen((_) => _openNotifications());

    // التطبيق كان مغلقاً والإشعار هو ما فتحه.
    final initial = await messaging.getInitialMessage();
    if (initial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openNotifications());
    }

    // التطبيق مفتوح الآن.
    FirebaseMessaging.onMessage.listen((message) {
      final text = message.notification?.body ?? message.notification?.title;
      if (text == null) return;
      messengerKey.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(text),
          action: SnackBarAction(label: 'عرض', onPressed: _openNotifications),
        ));
    });

    // رمز الجهاز قد يتغير: نحدّثه في الطلبات المنتظرة.
    messaging.onTokenRefresh.listen(_updateToken);
  }

  void _openNotifications() {
    navigatorKey.currentState?.pushNamed(AppRoutes.notifications);
  }

  Future<void> _updateToken(String token) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final mine = await FirebaseFirestore.instance
        .collection('notification_requests')
        .where('ownerUid', isEqualTo: uid)
        .where('status', isEqualTo: 'pending')
        .get();
    for (final doc in mine.docs) {
      await doc.reference.update({'fcmToken': token});
    }
  }
}
