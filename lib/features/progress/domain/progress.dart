/// Pure logic for the progress charts (no Flutter, no database).
library;

/// One working set (no warm-up) of an exercise, with its workout's date.
class SetRecord {
  const SetRecord({
    required this.workoutId,
    required this.startedAt,
    required this.weightKg,
    required this.reps,
  });

  final String workoutId;
  final DateTime startedAt;
  final double weightKg;
  final int reps;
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

/// What the exercise chart measures. Bodyweight exercises (always 0 kg)
/// are measured by reps; everything else by weight.
enum ProgressMetric { weight, reps }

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

/// The heaviest set wins; with the same weight, the one with more reps.
bool _isBetter(SetRecord a, SetRecord b) =>
    a.weightKg > b.weightKg || (a.weightKg == b.weightKg && a.reps > b.reps);

/// Best set of each workout, oldest workout first.
ExerciseProgress exerciseProgress(Iterable<SetRecord> sets) {
  final bestByWorkout = <String, SetRecord>{};
  SetRecord? best;
  for (final set in sets) {
    final current = bestByWorkout[set.workoutId];
    if (current == null || _isBetter(set, current)) {
      bestByWorkout[set.workoutId] = set;
    }
    if (best == null || _isBetter(set, best)) best = set;
  }

  final sessions = bestByWorkout.values.toList()
    ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
  final metric = sessions.any((s) => s.weightKg > 0)
      ? ProgressMetric.weight
      : ProgressMetric.reps;

  return ExerciseProgress(
    metric: metric,
    points: [
      for (final s in sessions)
        ProgressPoint(
          s.startedAt,
          metric == ProgressMetric.weight ? s.weightKg : s.reps.toDouble(),
        ),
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
