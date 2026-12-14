import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/text_utils.dart';
import 'package:pharmacy_app/core/working_hours.dart';

DateTime at(int h, [int m = 0]) => DateTime(2026, 11, 14, h, m);

void main() {
  group('openStatusAt', () {
    const hours = '8 صباحاً – 11 مساءً';

    test('داخل الدوام', () {
      expect(openStatusAt(hours, at(10)), OpenStatus.open);
      expect(openStatusAt(hours, at(8)), OpenStatus.open);
      expect(openStatusAt(hours, at(22, 59)), OpenStatus.open);
    });

    test('خارج الدوام (النهاية غير شاملة)', () {
      expect(openStatusAt(hours, at(7, 59)), OpenStatus.closed);
      expect(openStatusAt(hours, at(23)), OpenStatus.closed);
      expect(openStatusAt(hours, at(2)), OpenStatus.closed);
    });

    test('24 ساعة', () {
      expect(openStatusAt('24 ساعة', at(3)), OpenStatus.open);
    });

    test('دوام عبر منتصف الليل', () {
      const night = '10 مساءً – 6 صباحاً';
      expect(openStatusAt(night, at(23)), OpenStatus.open);
      expect(openStatusAt(night, at(3)), OpenStatus.open);
      expect(openStatusAt(night, at(12)), OpenStatus.closed);
    });

    test('الأرقام العربية والاختصارات', () {
      expect(openStatusAt('٨ ص - ١٠ م', at(9)), OpenStatus.open);
      expect(openStatusAt('٨ ص - ١٠ م', at(22, 30)), OpenStatus.closed);
    });

    test('نظام 24 ساعة بدون ص/م', () {
      expect(openStatusAt('8 - 23', at(12)), OpenStatus.open);
      expect(openStatusAt('8 - 23', at(23, 30)), OpenStatus.closed);
    });

    test('12 ظهراً و12 ليلاً', () {
      expect(openStatusAt('12 مساءً – 6 مساءً', at(12)), OpenStatus.open);
      expect(openStatusAt('12 صباحاً – 6 صباحاً', at(0, 30)), OpenStatus.open);
    });

    test('نصوص غير مفهومة أو فارغة', () {
      expect(openStatusAt(null, at(10)), OpenStatus.unknown);
      expect(openStatusAt('  ', at(10)), OpenStatus.unknown);
      expect(openStatusAt('يومياً', at(10)), OpenStatus.unknown);
      expect(openStatusAt('من الصباح', at(10)), OpenStatus.unknown);
    });
  });

  test('صيغة عدد العلب', () {
    expect(boxesText(1), 'علبة واحدة');
    expect(boxesText(2), 'علبتان');
    expect(boxesText(3), '3 علب');
    expect(boxesText(10), '10 علب');
    expect(boxesText(11), '11 علبة');
    expect(boxesText(24), '24 علبة');
  });
}
