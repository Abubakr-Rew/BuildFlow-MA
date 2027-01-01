import 'package:buildflow/core/utils/number_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NumberText.parse', () {
    for (final (text, value) in [
      ('50', 50.0),
      ('1,5', 1.5),
      ('1.5', 1.5),
      ('112 500,50', 112500.5),
      ('112\u00a0500', 112500.0),
      (' 7 ', 7.0),
      ('5,', 5.0),
      (',5', 0.5),
    ]) {
      test('«$text» → $value', () => expect(NumberText.parse(text), value));
    }

    for (final text in ['', 'много', '-5', '1,5,5', '1e5', 'NaN', '5 шт', ',']) {
      test('«$text» is not a number', () {
        expect(NumberText.parse(text), isNull);
      });
    }
  });

  test('what is shown can be typed back', () {
    for (final value in [0.5, 1.25, 42.0, 999.99, 112500.5, 1234567.0]) {
      expect(NumberText.parse(NumberText.amount(value)), value);
    }
  });

  test('a quantity keeps three decimals, an amount two', () {
    expect(NumberText.quantity(1.125), '1,125');
    expect(NumberText.amount(100), '100');
  });
}
