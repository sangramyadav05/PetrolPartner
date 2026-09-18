import 'package:flutter_test/flutter_test.dart';

import 'package:petrolpartner_mobile/src/auth/validation.dart';

void main() {
  test('validates login fields', () {
    expect(validateEmail('person@example.com'), isNull);
    expect(validateEmail('invalid'), isNotNull);
    expect(validatePassword('StrongPass123!'), isNull);
    expect(validatePassword('short'), isNotNull);
  });

  test('validates registration fields', () {
    expect(validateRequired('Aarav', 'Name'), isNull);
    expect(validateRequired('', 'Name'), isNotNull);
    expect(validatePhone('+919876543210'), isNull);
    expect(validatePhone('123'), isNotNull);
  });

  test('validates phone OTP', () {
    expect(validateOtp('123456'), isNull);
    expect(validateOtp('12345'), isNotNull);
    expect(validateOtp('abcdef'), isNotNull);
  });
}
