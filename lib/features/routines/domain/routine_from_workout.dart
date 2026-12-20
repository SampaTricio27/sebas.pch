import '../../../core/database/enums.dart';
import '../../workouts/data/workout_models.dart';
import '../data/routine_models.dart';

/// Turns a workout the user already did into a routine day, so next time
/// they don't have to look for the exercises again.
///
/// Per exercise:
/// - sets: the routine target if it had one, otherwise the working sets
///   done (warm-ups don't count), at least 1.
/// - reps: the routine target if it had one, otherwise the lowest and the
///   highest reps done. Nothing logged → 8–12.
/// - time and cardio exercises have no reps: 0–0 ("3 series").
RoutineDayDraft routineDayFromWorkout(WorkoutDetail detail, {String? name}) {
  return RoutineDayDraft(
    name: name ?? detail.workout.name ?? '',
    exercises: [for (final e in detail.exercises) _plan(e)],
  );
}

/// The same plan, ready for `startWorkout` ("Repetir entrenamiento").
List<PlannedWorkoutExercise> plannedFromWorkout(WorkoutDetail detail) => [
  for (final p in detail.exercises.map(_plan))
    PlannedWorkoutExercise(
      exerciseId: p.exerciseId,
      targetSets: p.sets,
      targetRepsMin: p.repsMin,
      targetRepsMax: p.repsMax,
    ),
];

const _defaultRepsMin = 8;
const _defaultRepsMax = 12;

RoutineExerciseDraft _plan(WorkoutExerciseDetail item) {
  final entry = item.entry;
  final working = item.sets.where((s) => !s.isWarmup).toList();
  final timed = item.exercise.tracking != ExerciseTracking.weightReps;

  final sets = entry.targetSets ?? (working.isEmpty ? 1 : working.length);

  int repsMin;
  int repsMax;
  if (timed) {
    (repsMin, repsMax) = (0, 0);
  } else if (entry.targetRepsMin != null && entry.targetRepsMax != null) {
    (repsMin, repsMax) = (entry.targetRepsMin!, entry.targetRepsMax!);
  } else if (working.isEmpty) {
    (repsMin, repsMax) = (_defaultRepsMin, _defaultRepsMax);
  } else {
    final reps = working.map((s) => s.reps);
    repsMin = reps.reduce((a, b) => a < b ? a : b);
    repsMax = reps.reduce((a, b) => a > b ? a : b);
  }

  return RoutineExerciseDraft(
    exerciseId: item.exercise.id,
    sets: sets < 1 ? 1 : sets,
    repsMin: repsMin,
    repsMax: repsMax,
    restSeconds: switch (item.exercise.tracking) {
      ExerciseTracking.weightReps => 90,
      ExerciseTracking.time => 60,
      ExerciseTracking.cardio => 60,
    },
  );
}
