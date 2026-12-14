import '../../../core/database/app_database.dart';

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
