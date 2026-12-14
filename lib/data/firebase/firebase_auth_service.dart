import 'package:cloud_firestore/cloud_firestore.dart'
    show FieldValue, FirebaseFirestore;
import 'package:firebase_auth/firebase_auth.dart'
    show FirebaseAuth, FirebaseAuthException;
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../auth_service.dart';
import 'firestore_mappers.dart';

/// مصادقة الصيدليات بـ Firebase Authentication (بريد وكلمة مرور)،
/// ومستند الصيدلية في `pharmacies/{uid}` (المعرّف = uid الحساب).
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth, FirebaseFirestore? db})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password);
      final uid = cred.user!.uid;
      final doc = await _db.collection('pharmacies').doc(uid).get();
      return AuthResult(
        pharmacyId: uid,
        profileComplete: PharmacyMapper.isProfileComplete(doc.data()),
      );
    } on FirebaseAuthException catch (e) {
      throw signInError(e.code);
    }
  }

  @override
  Future<AuthResult> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim();
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: cleanEmail, password: password);
      final user = cred.user!;
      try {
        await _db.collection('pharmacies').doc(user.uid).set({
          'name': name.trim(),
          'phone': phone.trim(),
          'email': cleanEmail.toLowerCase(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (_) {
        // فشلت كتابة مستند الصيدلية: نحذف الحساب حتى لا يبقى حساب بلا بيانات.
        await user.delete();
        throw const AuthException('تعذر إنشاء الحساب، حاول مرة أخرى');
      }
      return AuthResult(pharmacyId: user.uid, profileComplete: false);
    } on FirebaseAuthException catch (e) {
      throw registerError(e.code);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      // لا نكشف هل البريد مسجل أم لا.
      if (e.code == 'user-not-found') return;
      throw signInError(e.code);
    }
  }

  /// أخطاء الدخول ← رسائل عربية (دالة نقية لتُختبر).
  @visibleForTesting
  static AuthException signInError(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        return const AuthException(
          'البريد الإلكتروني أو كلمة المرور غير صحيحة',
          code: AuthErrorCode.invalidCredentials,
        );
      case 'user-disabled':
        return const AuthException('هذا الحساب موقوف');
      case 'too-many-requests':
        return const AuthException('محاولات كثيرة، حاول مرة أخرى لاحقاً');
      case 'network-request-failed':
        return const AuthException('تعذر الاتصال بالإنترنت، تحقق من اتصالك');
      default:
        return const AuthException('تعذر تسجيل الدخول، حاول مرة أخرى');
    }
  }

  /// أخطاء إنشاء الحساب ← رسائل عربية.
  @visibleForTesting
  static AuthException registerError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return const AuthException(
          'هذا البريد الإلكتروني مسجل مسبقاً',
          code: AuthErrorCode.emailInUse,
        );
      case 'weak-password':
        return const AuthException(
          'كلمة المرور ضعيفة، يجب ألا تقل عن 6 أحرف',
          code: AuthErrorCode.weakPassword,
        );
      case 'invalid-email':
        return const AuthException('صيغة البريد الإلكتروني غير صحيحة');
      case 'network-request-failed':
        return const AuthException('تعذر الاتصال بالإنترنت، تحقق من اتصالك');
      default:
        return const AuthException('تعذر إنشاء الحساب، حاول مرة أخرى');
    }
  }
}
