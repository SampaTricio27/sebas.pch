import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../data/workout_models.dart';
import '../data/workout_repository.dart';
import 'active_workout_screen.dart';
import 'workout_providers.dart';

/// Starts a workout with [exercises] already added and opens it.
/// If a workout is already in progress, it is opened instead (with a note).
Future<void> startPlannedWorkout(
  BuildContext context,
  WidgetRef ref, {
  String? name,
  String? routineDayId,
  required List<PlannedWorkoutExercise> exercises,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final alreadyActive = ref.read(activeWorkoutProvider).value != null;

  await ref
      .read(workoutRepositoryProvider)
      .startWorkout(
        name: name,
        routineDayId: routineDayId,
        exercises: exercises,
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
