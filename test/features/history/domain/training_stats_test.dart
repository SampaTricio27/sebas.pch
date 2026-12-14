import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/history/domain/training_stats.dart';

void main() {
  // 2026-12-14 is a Monday.
  final monday = DateTime(2026, 12, 14);

  group('startOfWeek', () {
    test('goes back to Monday', () {
      expect(startOfWeek(DateTime(2026, 12, 20, 22)), monday); // Sunday night
      expect(startOfWeek(monday), monday);
    });

    test('crosses month and year boundaries', () {
      expect(startOfWeek(DateTime(2027, 1, 1)), DateTime(2026, 12, 28));
    });
  });

  group('weeklyStreak', () {
    DateTime weeksAgo(int n, {int plusDays = 0}) =>
        DateTime(monday.year, monday.month, monday.day - 7 * n + plusDays);

    test('no training means no streak', () {
      final streak = weeklyStreak([], monday);
      expect((streak.current, streak.best), (0, 0));
    });

    test('several days in the same week count as one week', () {
      final days = [weeksAgo(0), weeksAgo(0, plusDays: 2)];
      expect(weeklyStreak(days, monday).current, 1);
    });

    test('this week not trained yet does not break the streak', () {
      final days = [weeksAgo(1), weeksAgo(2), weeksAgo(3, plusDays: 4)];
      final streak = weeklyStreak(days, monday);
      expect(streak.current, 3);
    });

    test('a missing week breaks the streak, best is remembered', () {
      final days = [
        weeksAgo(0),
        // week 1 missing
        weeksAgo(2), weeksAgo(3), weeksAgo(4), weeksAgo(5),
      ];
      final streak = weeklyStreak(days, monday);
      expect(streak.current, 1);
      expect(streak.best, 4);
    });

    test('two weeks without training means streak 0', () {
      final streak = weeklyStreak([weeksAgo(2)], monday);
      expect(streak.current, 0);
      expect(streak.best, 1);
    });
  });

  test('workoutsInMonth counts workouts, not days', () {
    final days = [
      DateTime(2026, 12, 1),
      DateTime(2026, 12, 1, 19), // second workout the same day
      DateTime(2026, 12, 31),
      DateTime(2026, 11, 30),
    ];
    expect(workoutsInMonth(days, 2026, 12), 3);
  });

  group('monthGridDays', () {
    test('December 2026 starting on Monday', () {
      final days = monthGridDays(2026, 12);
      expect(days.length % 7, 0);
      expect(days.first, DateTime(2026, 11, 30)); // Monday before Dec 1 (Tue)
      expect(days.last.weekday, DateTime.sunday);
      expect(days, contains(DateTime(2026, 12, 31)));
    });

    test('a month that starts on the first weekday has no leading days', () {
      // June 2026 starts on Monday.
      expect(monthGridDays(2026, 6).first, DateTime(2026, 6, 1));
    });

    test('can start on Sunday', () {
      final days = monthGridDays(2026, 12, firstWeekday: DateTime.sunday);
      expect(days.first, DateTime(2026, 11, 29));
    });
  });
}
