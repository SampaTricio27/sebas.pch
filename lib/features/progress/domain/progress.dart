/// Pure logic for the progress charts (no Flutter, no database).
library;

import '../../../core/database/enums.dart';

/// One working set (no warm-up) of an exercise, with its workout's date.
class SetRecord {
  const SetRecord({
    required this.workoutId,
    required this.startedAt,
    required this.weightKg,
    required this.reps,
    this.durationSeconds,
    this.distanceKm,
  });

  final String workoutId;
  final DateTime startedAt;
  final double weightKg;
  final int reps;
  final int? durationSeconds;
  final double? distanceKm;
}

/// A point of a chart: a date and a value (kg or reps).
class ProgressPoint {
  const ProgressPoint(this.date, this.value);

  final DateTime date;
  final double value;

  @override
  bool operator ==(Object other) =>
      other is ProgressPoint && other.date == date && other.value == value;

  @override
  int get hashCode => Object.hash(date, value);

  @override
  String toString() => 'ProgressPoint($date, $value)';
}

/// What the exercise chart measures:
/// - weight: heaviest set (kg); bodyweight exercises (always 0 kg) by reps.
/// - duration (seconds): timed exercises, and cardio without distance.
/// - distance (km): cardio where a distance was written down.
enum ProgressMetric { weight, reps, duration, distance }

class ExerciseProgress {
  const ExerciseProgress({
    required this.metric,
    required this.points,
    required this.best,
  });

  final ProgressMetric metric;

  /// One point per workout, oldest first.
  final List<ProgressPoint> points;

  /// The best set ever (heaviest; with equal weight, the most reps).
  final SetRecord? best;
}

/// The value of a set for [metric].
double metricValue(SetRecord set, ProgressMetric metric) => switch (metric) {
  ProgressMetric.weight => set.weightKg,
  ProgressMetric.reps => set.reps.toDouble(),
  ProgressMetric.duration => (set.durationSeconds ?? 0).toDouble(),
  ProgressMetric.distance => set.distanceKm ?? 0,
};

/// Picks the metric from how the exercise is recorded and from the data.
ProgressMetric metricFor(List<SetRecord> sets, ExerciseTracking tracking) {
  switch (tracking) {
    case ExerciseTracking.weightReps:
      return sets.any((s) => s.weightKg > 0)
          ? ProgressMetric.weight
          : ProgressMetric.reps;
    case ExerciseTracking.time:
      return ProgressMetric.duration;
    case ExerciseTracking.cardio:
      return sets.any((s) => (s.distanceKm ?? 0) > 0)
          ? ProgressMetric.distance
          : ProgressMetric.duration;
  }
}

/// True if [a] beats [b] for [metric]; with the same value, more reps win.
bool isBetterSet(SetRecord a, SetRecord b, ProgressMetric metric) {
  final va = metricValue(a, metric);
  final vb = metricValue(b, metric);
  return va > vb || (va == vb && a.reps > b.reps);
}

/// The best of [sets] for [metric] (null if empty).
SetRecord? bestSetOf(Iterable<SetRecord> sets, ProgressMetric metric) {
  SetRecord? best;
  for (final s in sets) {
    if (best == null || isBetterSet(s, best, metric)) best = s;
  }
  return best;
}

/// Best set of each workout, oldest workout first. With equal weight, the
/// set with more reps wins.
ExerciseProgress exerciseProgress(
  Iterable<SetRecord> sets, {
  ExerciseTracking tracking = ExerciseTracking.weightReps,
}) {
  final all = sets.toList();
  final metric = metricFor(all, tracking);

  bool isBetter(SetRecord a, SetRecord b) => isBetterSet(a, b, metric);

  final bestByWorkout = <String, SetRecord>{};
  SetRecord? best;
  for (final set in all) {
    final current = bestByWorkout[set.workoutId];
    if (current == null || isBetter(set, current)) {
      bestByWorkout[set.workoutId] = set;
    }
    if (best == null || isBetter(set, best)) best = set;
  }

  final sessions = bestByWorkout.values.toList()
    ..sort((a, b) => a.startedAt.compareTo(b.startedAt));

  return ExerciseProgress(
    metric: metric,
    points: [
      for (final s in sessions)
        ProgressPoint(s.startedAt, metricValue(s, metric)),
    ],
    best: best,
  );
}

/// Change between the first and the last point (0 with fewer than 2).
double changeOf(List<ProgressPoint> points) =>
    points.length < 2 ? 0 : points.last.value - points.first.value;

/// Y axis limits with some room above and below, so the line never
/// touches the edges. A flat line gets ±1 around its value.
({double min, double max}) chartRange(List<ProgressPoint> points) {
  if (points.isEmpty) return (min: 0, max: 1);
  var low = points.first.value;
  var high = low;
  for (final p in points) {
    if (p.value < low) low = p.value;
    if (p.value > high) high = p.value;
  }
  if (high == low) {
    return (min: (low - 1).clamp(0, double.infinity).toDouble(), max: high + 1);
  }
  final margin = (high - low) * 0.1;
  final min = (low - margin).clamp(0, double.infinity).toDouble();
  return (min: min, max: high + margin);
}
