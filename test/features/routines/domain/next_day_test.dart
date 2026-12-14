import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/routines/domain/next_day.dart';

void main() {
  const days = ['a', 'b', 'c'];

  test('starts with the first day', () {
    expect(nextDayIndex(days, null), 0);
  });

  test('continues after the last trained day and wraps around', () {
    expect(nextDayIndex(days, 'a'), 1);
    expect(nextDayIndex(days, 'b'), 2);
    expect(nextDayIndex(days, 'c'), 0);
  });

  test('a day from an old routine restarts from the first', () {
    expect(nextDayIndex(days, 'old'), 0);
  });
}
