import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/utils/number_format.dart';

void main() {
  test('formatWeight uses decimal comma and drops useless zeros', () {
    expect(formatWeight(60), '60');
    expect(formatWeight(100), '100');
    expect(formatWeight(62.5), '62,5');
    expect(formatWeight(1.25), '1,25');
    expect(formatWeight(0), '0');
  });

  test('parseDecimal accepts comma or dot', () {
    expect(parseDecimal('62,5'), 62.5);
    expect(parseDecimal('62.5'), 62.5);
    expect(parseDecimal(' 40 '), 40);
    expect(parseDecimal(''), isNull);
    expect(parseDecimal('abc'), isNull);
  });

  test('formatThousands uses dots', () {
    expect(formatThousands(0), '0');
    expect(formatThousands(999), '999');
    expect(formatThousands(12480), '12.480');
    expect(formatThousands(1234567.6), '1.234.568');
  });
}
