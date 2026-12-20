import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../workouts/data/workout_models.dart';
import '../../workouts/presentation/start_planned_workout.dart';
import '../data/routine_models.dart';

/// Starts a workout with the exercises of [day] and opens it.
/// If a workout is already in progress, it is opened instead (with a note).
Future<void> startRoutineDay(
  BuildContext context,
  WidgetRef ref,
  RoutineDayDetail day,
) {
  return startPlannedWorkout(
    context,
    ref,
    name: day.day.name,
    routineDayId: day.day.id,
    exercises: [
      for (final e in day.exercises)
        PlannedWorkoutExercise(
          exerciseId: e.entry.exerciseId,
          targetSets: e.entry.sets,
          targetRepsMin: e.entry.repsMin,
          targetRepsMax: e.entry.repsMax,
        ),
    ],
  );
}
