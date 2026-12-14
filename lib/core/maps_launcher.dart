import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/app_snackbar.dart';

typedef DirectionsOpener = Future<void> Function(
  BuildContext context, {
  required double latitude,
  required double longitude,
  required String label,
});

/// يفتح تطبيق خرائط Google المثبت على الهاتف للتوجيه إلى الموقع، بدل عرض
/// الخريطة داخل التطبيق. نجرب بالترتيب حتى ينجح أحدها:
/// 1. `google.navigation:` يفتح Google Maps مباشرة في وضع التوجيه.
/// 2. `geo:` يفتح أي تطبيق خرائط مثبت.
/// 3. رابط ويب يفتح تطبيق الخرائط أو المتصفح.
Future<void> openDirections(
  BuildContext context, {
  required double latitude,
  required double longitude,
  required String label,
}) async {
  final attempts = <Uri>[
    Uri.parse('google.navigation:q=$latitude,$longitude&mode=d'),
    Uri.parse(
        'geo:$latitude,$longitude?q=$latitude,$longitude(${Uri.encodeComponent(label)})'),
    Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '$latitude,$longitude',
    }),
  ];

  for (final uri in attempts) {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // نجرب الخيار التالي.
    }
  }
  if (context.mounted) showAppSnackBar(context, 'تعذر فتح تطبيق الخرائط');
}
