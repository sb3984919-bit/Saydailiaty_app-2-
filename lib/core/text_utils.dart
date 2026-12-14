/// توحيد صيغة النص لأغراض البحث (search_key): أحرف صغيرة، إزالة التشكيل
/// والتطويل، توحيد الألف والتاء المربوطة والألف المقصورة، وضغط المسافات.
String normalizeKey(String input) {
  var s = input.trim().toLowerCase();
  s = s.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');
  s = s.replaceAll(RegExp('[\u0623\u0625\u0622]'), '\u0627'); // أ إ آ -> ا
  s = s.replaceAll('\u0629', '\u0647'); // ة -> ه
  s = s.replaceAll('\u0649', '\u064A'); // ى -> ي
  s = s.replaceAll(RegExp(r'\s+'), ' ');
  return s;
}

/// عدد صحيح بلا كسور، وإلا خانتان عشريتان.
String formatNumber(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

/// النص بعد قص المسافات، أو null إذا كان فارغاً.
String? blankToNull(String? s) {
  final t = s?.trim();
  return (t == null || t.isEmpty) ? null : t;
}

/// عدد العلب بصيغة عربية صحيحة (علبة واحدة، علبتان، 3 إلى 10 علب، 11 علبة).
String boxesText(int n) {
  if (n == 1) return 'علبة واحدة';
  if (n == 2) return 'علبتان';
  if (n >= 3 && n <= 10) return '$n علب';
  return '$n علبة';
}

/// وقت نسبي بصيغة عربية صحيحة: الآن، قبل دقيقتين، قبل ساعة، أمس، قبل 3 أيام...
String relativeTimeText(DateTime time, DateTime now) {
  final diff = now.difference(time);
  if (diff.inMinutes < 1) return 'الآن';

  if (diff.inMinutes < 60) {
    final n = diff.inMinutes;
    if (n == 1) return 'قبل دقيقة';
    if (n == 2) return 'قبل دقيقتين';
    if (n <= 10) return 'قبل $n دقائق';
    return 'قبل $n دقيقة';
  }

  if (diff.inHours < 24) {
    final n = diff.inHours;
    if (n == 1) return 'قبل ساعة';
    if (n == 2) return 'قبل ساعتين';
    if (n <= 10) return 'قبل $n ساعات';
    return 'قبل $n ساعة';
  }

  // بالأيام التقويمية: أمس، ثم قبل N أيام.
  final days = DateTime(now.year, now.month, now.day)
      .difference(DateTime(time.year, time.month, time.day))
      .inDays;
  if (days <= 1) return 'أمس';
  if (days == 2) return 'قبل يومين';
  if (days <= 10) return 'قبل $days أيام';
  if (days <= 30) return 'قبل $days يوماً';
  return '${time.day}/${time.month}/${time.year}';
}
