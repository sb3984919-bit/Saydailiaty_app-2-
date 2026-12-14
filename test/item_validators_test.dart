import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/validators.dart';

void main() {
  test('الاسم العلمي والشكل والتركيز', () {
    expect(Validators.scientificName(''), 'الاسم العلمي مطلوب');
    expect(Validators.scientificName('باراسيتامول'), isNull);
    expect(Validators.scientificName('ا' * 101), isNotNull);
    expect(Validators.formStrength('  '), 'الشكل والتركيز مطلوب');
    expect(Validators.formStrength('أقراص 500 مجم'), isNull);
    expect(Validators.formStrength('ا' * 61), isNotNull);
  });

  test('الكمية: عدد صحيح من 0 إلى مليون', () {
    expect(Validators.quantity(''), 'الكمية مطلوبة');
    expect(Validators.quantity('0'), isNull);
    expect(Validators.quantity('24'), isNull);
    expect(Validators.quantity('٢٤'), isNull);
    expect(Validators.quantity('2.5'), 'الكمية يجب أن تكون عدداً صحيحاً');
    expect(Validators.quantity('abc'), 'الكمية يجب أن تكون عدداً صحيحاً');
    expect(Validators.quantity('-1'), 'الكمية لا يمكن أن تكون سالبة');
    expect(Validators.quantity('1000001'), 'الكمية كبيرة جداً');
  });

  test('السعر: رقم لا يقل عن صفر', () {
    expect(Validators.price(''), 'السعر مطلوب');
    expect(Validators.price('0'), isNull);
    expect(Validators.price('1500'), isNull);
    expect(Validators.price('1500.5'), isNull);
    expect(Validators.price('١٥٠٠٫٥'), isNull);
    expect(Validators.price('abc'), 'السعر يجب أن يكون رقماً');
    expect(Validators.price('-5'), 'السعر لا يمكن أن يكون سالباً');
  });

  test('تحويل الأرقام العربية', () {
    expect(Validators.parseInt('١٢'), 12);
    expect(Validators.parseNumber('١٢٫٥'), 12.5);
    expect(Validators.parseNumber('1,5'), 1.5);
    expect(Validators.parseInt(null), isNull);
  });
}
