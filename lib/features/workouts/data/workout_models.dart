import '../../../core/database/app_database.dart';
import '../../../core/database/enums.dart';

/// A workout with everything needed to show it on screen:
/// its exercises (in order) and the sets of each exercise.
class WorkoutDetail {
  const WorkoutDetail({required this.workout, required this.exercises});

  final Workout workout;
  final List<WorkoutExerciseDetail> exercises;

  bool get isInProgress => workout.endedAt == null;
}

/// One exercise inside a workout, with its catalog info and its sets.
class WorkoutExerciseDetail {
  const WorkoutExerciseDetail({
    required this.entry,
    required this.exercise,
    required this.sets,
  });

  /// The row of `workout_exercises` (order, notes, ids).
  final WorkoutExercise entry;

  /// The catalog exercise (name, muscle group, equipment).
  final Exercise exercise;

  /// Sets ordered by set number. Soft-deleted sets are never included.
  final List<ExerciseSet> sets;
}

/// One finished workout as shown in the history list (totals only).
class WorkoutSummary {
  const WorkoutSummary({
    required this.id,
    required this.name,
    required this.startedAt,
    required this.endedAt,
    required this.exerciseCount,
    required this.setCount,
    required this.volumeKg,
  });

  final String id;
  final String? name;
  final DateTime startedAt;
  final DateTime endedAt;
  final int exerciseCount;
  final int setCount;

  /// Sum of weight × reps of the working sets (warm-ups excluded).
  final double volumeKg;

  Duration get duration => endedAt.difference(startedAt);
}

/// An exercise to add when a workout starts from a routine day.
class PlannedWorkoutExercise {
  const PlannedWorkoutExercise({
    required this.exerciseId,
    required this.targetSets,
    required this.targetRepsMin,
    required this.targetRepsMax,
  });

  final String exerciseId;
  final int targetSets;
  final int targetRepsMin;
  final int targetRepsMax;
}

/// An exercise that appears in finished workouts (for the progress chart).
class TrainedExercise {
  const TrainedExercise({
    required this.id,
    required this.name,
    required this.sessionCount,
    this.tracking = ExerciseTracking.weightReps,
  });

  final String id;
  final String name;
  final ExerciseTracking tracking;

  /// In how many finished workouts it was done.
  final int sessionCount;
}
