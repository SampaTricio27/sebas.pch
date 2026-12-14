import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../workouts/data/workout_models.dart';
import '../../workouts/data/workout_repository.dart';
import '../../workouts/presentation/active_workout_screen.dart';
import '../../workouts/presentation/workout_providers.dart';
import '../data/routine_models.dart';

/// Starts a workout with the exercises of [day] and opens it.
/// If a workout is already in progress, it is opened instead (with a note).
Future<void> startRoutineDay(
  BuildContext context,
  WidgetRef ref,
  RoutineDayDetail day,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final alreadyActive = ref.read(activeWorkoutProvider).value != null;

  await ref
      .read(workoutRepositoryProvider)
      .startWorkout(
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
  if (alreadyActive) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.workoutAlreadyInProgress)),
    );
  }
  if (!context.mounted) return;
  await Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const ActiveWorkoutScreen()));
}
