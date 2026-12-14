import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/utils/duration_format.dart';

void main() {
  test('formats minutes and seconds', () {
    expect(formatElapsed(const Duration(seconds: 9)), '00:09');
    expect(formatElapsed(const Duration(minutes: 5, seconds: 9)), '05:09');
  });

  test('adds hours when needed', () {
    expect(
      formatElapsed(const Duration(hours: 1, minutes: 2, seconds: 3)),
      '1:02:03',
    );
  });

  test('never shows negative time', () {
    expect(formatElapsed(const Duration(seconds: -5)), '00:00');
  });
}
