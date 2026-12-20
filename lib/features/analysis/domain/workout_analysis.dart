/// "Cómo te fue": a rule-based review of a workout (no Flutter, no
/// database, no internet). Compares each exercise with the user's own
/// history and suggests the next step. Later the AI chatbot can read these
/// same insights and explain them in its own words.
library;

import '../../../core/database/enums.dart';
import '../../progress/domain/progress.dart';
import '../../workouts/data/workout_models.dart';

/// One thing worth telling about an exercise.
sealed class Insight {
  const Insight();
}

/// First time this exercise is logged: today sets the mark to beat.
class FirstTime extends Insight {
  const FirstTime();
}

/// Best set ever (by [metric]).
class NewRecord extends Insight {
  const NewRecord(this.best, this.metric);
  final SetRecord best;
  final ProgressMetric metric;
}

/// Today's best set against the best set of the previous session.
/// [delta] is in the metric's unit (kg, reps, seconds, km); when the value
/// is the same, [repsDelta] says if there were more reps.
class ComparedToLast extends Insight {
  const ComparedToLast({
    required this.metric,
    required this.today,
    required this.last,
  });
  final ProgressMetric metric;
  final SetRecord today;
  final SetRecord last;

  double get delta => metricValue(today, metric) - metricValue(last, metric);
  int get repsDelta => today.reps - last.reps;

  /// 1 better, 0 same, -1 worse.
  int get trend {
    if (delta != 0) return delta > 0 ? 1 : -1;
    if (metric == ProgressMetric.weight && repsDelta != 0) {
      return repsDelta > 0 ? 1 : -1;
    }
    return 0;
  }
}

/// Every working set reached the top of the rep range: time to go heavier
/// (progressive overload). [weightKg] = the weight used today.
class IncreaseWeight extends Insight {
  const IncreaseWeight({required this.reps, required this.weightKg});
  final int reps;
  final double weightKg;
}

/// Same, but without weight (push-ups, pull-ups…): more reps or a harder
/// variation.
class MakeItHarder extends Insight {
  const MakeItHarder({required this.reps});
  final int reps;
}

/// Fewer sets than the routine asked for.
class MissedSets extends Insight {
  const MissedSets({required this.done, required this.target});
  final int done;
  final int target;
}

class ExerciseAnalysis {
  const ExerciseAnalysis({required this.exercise, required this.insights});
  final WorkoutExerciseDetail exercise;
  final List<Insight> insights;

  /// A record or better than last time.
  bool get improved => insights.any(
    (i) => i is NewRecord || (i is ComparedToLast && i.trend > 0),
  );
}

class WorkoutAnalysis {
  const WorkoutAnalysis(this.exercises);
  final List<ExerciseAnalysis> exercises;

  int get recordCount =>
      exercises.where((e) => e.insights.any((i) => i is NewRecord)).length;

  int get improvedCount => exercises.where((e) => e.improved).length;

  /// Exercises that can be compared (logged before).
  int get comparableCount => exercises
      .where((e) => !e.insights.any((i) => i is FirstTime))
      .where((e) => e.insights.isNotEmpty)
      .length;
}

/// Without a routine target, reaching this many reps in every set means
/// the weight is too light (top of the usual 8–12 range).
const defaultTopReps = 12;

/// Reviews [detail]. [previous] holds, per exercise id, the working sets of
/// the user's finished workouts that started BEFORE this one.
WorkoutAnalysis analyzeWorkout(
  WorkoutDetail detail,
  Map<String, List<SetRecord>> previous,
) {
  return WorkoutAnalysis([
    for (final item in detail.exercises)
      ExerciseAnalysis(
        exercise: item,
        insights: _analyzeExercise(
          detail,
          item,
          previous[item.exercise.id] ?? const [],
        ),
      ),
  ]);
}

List<Insight> _analyzeExercise(
  WorkoutDetail detail,
  WorkoutExerciseDetail item,
  List<SetRecord> previous,
) {
  final working = item.sets.where((s) => !s.isWarmup).toList();
  final insights = <Insight>[];

  if (item.entry.targetSets case final target? when working.length < target) {
    insights.add(MissedSets(done: working.length, target: target));
  }
  if (working.isEmpty) return insights;

  final today = [
    for (final s in working)
      SetRecord(
        workoutId: detail.workout.id,
        startedAt: detail.workout.startedAt,
        weightKg: s.weightKg,
        reps: s.reps,
        durationSeconds: s.durationSeconds,
        distanceKm: s.distanceKm,
      ),
  ];
  // The same metric for today and the past (e.g. by weight if ever lifted).
  final metric = metricFor([...previous, ...today], item.exercise.tracking);
  final todayBest = bestSetOf(today, metric)!;

  if (previous.isEmpty) {
    insights.insert(0, const FirstTime());
  } else {
    final everBest = bestSetOf(previous, metric)!;
    if (isBetterSet(todayBest, everBest, metric)) {
      insights.insert(0, NewRecord(todayBest, metric));
    } else {
      final lastWorkoutId = previous.last.workoutId;
      final lastBest = bestSetOf(
        previous.where((s) => s.workoutId == lastWorkoutId),
        metric,
      )!;
      insights.insert(
        0,
        ComparedToLast(metric: metric, today: todayBest, last: lastBest),
      );
    }
  }

  // Progressive overload: only for weight × reps exercises.
  if (item.exercise.tracking == ExerciseTracking.weightReps) {
    final top = item.entry.targetRepsMax ?? defaultTopReps;
    final target = item.entry.targetSets ?? 1;
    final heaviest = working
        .map((s) => s.weightKg)
        .reduce((a, b) => a > b ? a : b);
    final allTop = working.every((s) => s.reps >= top);
    if (top > 0 && allTop && working.length >= target) {
      insights.add(
        heaviest > 0
            ? IncreaseWeight(reps: top, weightKg: heaviest)
            : MakeItHarder(reps: top),
      );
    }
  }
  return insights;
}
