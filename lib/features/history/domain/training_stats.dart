/// Pure functions about training days. No Flutter, no database:
/// easy to read and to test.
///
/// All dates here are *local calendar days* at midnight, built with
/// [dateOnly]. Days are moved with `DateTime(y, m, d + n)` (calendar
/// arithmetic) and never by adding a Duration of 24 h.
library;

/// The local calendar day of [moment], at midnight.
DateTime dateOnly(DateTime moment) {
  final local = moment.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// Monday of the week that contains [day].
DateTime startOfWeek(DateTime day) {
  final d = dateOnly(day);
  return DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday));
}

class StreakInfo {
  const StreakInfo({required this.current, required this.best});

  /// Weeks in a row, up to this week or the previous one.
  final int current;

  /// Longest run of weeks ever.
  final int best;
}

/// Weekly streak: consecutive weeks with at least one workout.
///
/// Rest days are part of training, so counting days would punish them.
/// The current week does not break the streak until it is over: if you
/// trained last week but not yet this week, the streak is still alive.
StreakInfo weeklyStreak(Iterable<DateTime> trainingDays, DateTime today) {
  final weeks = trainingDays.map(startOfWeek).toSet();
  if (weeks.isEmpty) return const StreakInfo(current: 0, best: 0);

  DateTime previousWeek(DateTime week) =>
      DateTime(week.year, week.month, week.day - 7);

  // Best: walk the weeks in order, counting runs of consecutive weeks.
  final sorted = weeks.toList()..sort();
  var best = 1;
  var run = 1;
  for (var i = 1; i < sorted.length; i++) {
    run = previousWeek(sorted[i]) == sorted[i - 1] ? run + 1 : 1;
    if (run > best) best = run;
  }

  // Current: start this week (or last week) and walk backwards.
  final thisWeek = startOfWeek(today);
  var week = weeks.contains(thisWeek) ? thisWeek : previousWeek(thisWeek);
  var current = 0;
  while (weeks.contains(week)) {
    current++;
    week = previousWeek(week);
  }

  return StreakInfo(current: current, best: best);
}

/// How many workouts started in the given month.
int workoutsInMonth(Iterable<DateTime> workoutDays, int year, int month) {
  return workoutDays
      .map(dateOnly)
      .where((d) => d.year == year && d.month == month)
      .length;
}

/// The days to draw for a month grid, starting on [firstWeekday]
/// (DateTime.monday … DateTime.sunday). Days of the previous and next
/// month fill the first and last rows; the result has a multiple of 7 days.
List<DateTime> monthGridDays(int year, int month, {int firstWeekday = 1}) {
  final first = DateTime(year, month);
  final leading = (first.weekday - firstWeekday + 7) % 7;
  final daysInMonth = DateTime(year, month + 1, 0).day;
  final total = ((leading + daysInMonth + 6) ~/ 7) * 7;
  return [
    for (var i = 0; i < total; i++) DateTime(year, month, 1 - leading + i),
  ];
}
