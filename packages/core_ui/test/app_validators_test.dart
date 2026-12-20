import 'package:core_ui/core_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final String phone in <String>[
    '9876543210',
    '9198765432',
    '+91 98765 43210',
    '919876543210',
    '09876543210',
  ]) {
    test('accepts $phone', () => expect(indianMobileValidator(phone), isNull));
  }

  for (final String phone in <String>[
    '',
    '5876543210',
    '987654321',
    '98765432101',
    '+1 9876543210',
    '98765abcde',
  ]) {
    test('rejects "$phone"', () {
      expect(indianMobileValidator(phone), isNotNull);
    });
  }
}
