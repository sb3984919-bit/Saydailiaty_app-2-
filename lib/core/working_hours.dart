import 'text_utils.dart';

enum OpenStatus { open, closed, unknown }

String _asciiDigits(String s) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  var out = s;
  for (var i = 0; i < 10; i++) {
    out = out.replaceAll(arabic[i], '$i');
  }
  return out;
}

final _timePattern = RegExp(
    r'(\d{1,2})(?::(\d{2}))?\s*(صباحاً|صباحا|مساءً|مساء|ص|م)?');

/// دقائق منذ منتصف الليل لوقت واحد، أو null إن كان غير صالح.
int? _minutes(RegExpMatch m) {
  final h = int.parse(m.group(1)!);
  final min = int.parse(m.group(2) ?? '0');
  if (h > 24 || min > 59) return null;

  var hour = h;
  final period = m.group(3);
  if (period != null) {
    final pm = period.startsWith('م'); // مساء أو م
    hour = h % 12 + (pm ? 12 : 0); // وإلا صباح أو ص
  }
  return (hour % 24) * 60 + min;
}

/// هل الصيدلية مفتوحة في [now] بحسب نص ساعات العمل؟
///
/// ساعات العمل في التحليل نص حر، فنفهم الصيغ الشائعة:
/// «8 صباحاً – 11 مساءً» و«٨ ص - ١٠ م» و«8 - 23» و«24 ساعة» (ويشمل
/// الدوام عبر منتصف الليل). ما لا نفهمه نعيده [OpenStatus.unknown].
OpenStatus openStatusAt(String? hours, DateTime now) {
  final text = _asciiDigits(blankToNull(hours) ?? '');
  if (text.isEmpty) return OpenStatus.unknown;
  if (RegExp(r'24\s*ساعة').hasMatch(text)) return OpenStatus.open;

  final matches = _timePattern.allMatches(text).toList();
  if (matches.length < 2) return OpenStatus.unknown;
  final start = _minutes(matches[0]);
  final end = _minutes(matches[1]);
  if (start == null || end == null) return OpenStatus.unknown;
  if (start == end) return OpenStatus.open;

  final nowMin = now.hour * 60 + now.minute;
  final isOpen = start < end
      ? (nowMin >= start && nowMin < end)
      : (nowMin >= start || nowMin < end); // دوام عبر منتصف الليل
  return isOpen ? OpenStatus.open : OpenStatus.closed;
}
