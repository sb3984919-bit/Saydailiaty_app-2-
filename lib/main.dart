import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app.dart';
import 'data/firebase/messaging_service.dart';
import 'firebase_options.dart';
import 'services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final navigatorKey = GlobalKey<NavigatorState>();
  final messengerKey = GlobalKey<ScaffoldMessengerState>();

  // نحاول تشغيل Firebase، وإن لم يكن مهيّأً يعمل التطبيق بالبيانات التجريبية.
  var firebaseReady = false;
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    Services.useFirebase();
    firebaseReady = true;
    debugPrint('✅ Firebase متصل: البيانات من Firestore.');
  } catch (e) {
    debugPrint('⚠️ Firebase غير مفعّل، يعمل التطبيق بالبيانات التجريبية: $e');
  }

  runApp(PharmacyApp(navigatorKey: navigatorKey, messengerKey: messengerKey));

  if (firebaseReady) {
    // استقبال الإشعارات بعد بدء الواجهة، وأي خطأ فيه لا يوقف التطبيق.
    unawaited(MessagingService(
      navigatorKey: navigatorKey,
      messengerKey: messengerKey,
    ).init().catchError((Object e) {
      debugPrint('تعذر تفعيل استقبال الإشعارات: $e');
    }));
  }
}
