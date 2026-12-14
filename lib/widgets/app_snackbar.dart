import 'package:flutter/material.dart';

/// رسالة قصيرة أسفل الشاشة (تستبدل أي رسالة سابقة).
void showAppSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
