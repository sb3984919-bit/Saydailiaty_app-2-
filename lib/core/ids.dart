import 'dart:math';

final Random _rng = Random();

/// معرّف فريد بسيط للسجلات التجريبية (في Firebase يتولى Firestore إنشاء المعرّف).
String newId() =>
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}'
    '${_rng.nextInt(1 << 30).toRadixString(36)}';
