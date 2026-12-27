import 'package:flutter_test/flutter_test.dart';
import 'package:project/amount_validation.dart';
void main() {
  test('rejects invalid amounts', () {
    for (final input in ['', 'abc', '0', '-1', 'NaN', 'Infinity', '-Infinity', '1e999']) {
      expect(parsePositiveAmount(input), isNull, reason: input);
    }
  });
  test('accepts positive amounts', () {
    expect(parsePositiveAmount(' 12.125 '), 12.125);
    expect(parsePositiveAmount('1'), 1);
  });
}
