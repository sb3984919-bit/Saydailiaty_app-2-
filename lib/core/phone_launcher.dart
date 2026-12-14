import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

typedef PhoneCaller = Future<void> Function(BuildContext context, String phone);

/// يفتح تطبيق الاتصال برقم الصيدلية.
Future<void> callPhone(BuildContext context, String phone) async {
  var ok = false;
  try {
    ok = await launchUrl(
      Uri(scheme: 'tel', path: phone),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    ok = false;
  }
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('تعذر فتح تطبيق الاتصال')));
  }
}
