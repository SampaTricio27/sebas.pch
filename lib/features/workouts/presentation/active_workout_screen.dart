import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/elapsed_time_text.dart';
import '../../../core/database/enums.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/utils/weight_units.dart';
import '../../settings/data/settings_repository.dart';
import '../../settings/presentation/settings_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../exercises/presentation/exercise_picker_screen.dart';
import '../data/workout_models.dart';
import '../data/workout_repository.dart';
import 'widgets/exercise_card.dart';
import 'workout_providers.dart';

enum _MenuAction { discard }

/// The workout in progress: stopwatch, exercises with their sets,
/// and the actions to add exercises, finish or discard.
class ActiveWorkoutScreen extends ConsumerWidget {
  const ActiveWorkoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(activeWorkoutProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.activeWorkoutTitle),
            if (detail != null)
              ElapsedTimeText(
                since: detail.workout.startedAt,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
          ],
        ),
        actions: [
          if (detail != null) ...[
            _WeightUnitToggle(),
            TextButton(
              onPressed: () => _finish(context, ref, detail),
              child: Text(l10n.finishWorkout),
            ),
            PopupMenuButton<_MenuAction>(
              onSelected: (_) => _discard(context, ref, detail),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: _MenuAction.discard,
                  child: Text(l10n.discardWorkout),
                ),
              ],
            ),
          ],
        ],
      ),
      body: detail == null || detail.exercises.isEmpty
          ? Center(child: Text(l10n.noExercisesYet))
          : ListView(
              // Extra space at the bottom so the button never hides a set.
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                for (final item in detail.exercises)
                  ExerciseCard(key: ValueKey(item.entry.id), item: item),
              ],
            ),
      floatingActionButton: detail == null
          ? null
          : FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: Text(l10n.addExercise),
              onPressed: () => _addExercise(context, ref, detail),
            ),
    );
  }

  Future<void> _addExercise(
    BuildContext context,
    WidgetRef ref,
    WorkoutDetail detail,
  ) async {
    final exercise = await Navigator.of(context).push<Exercise>(
      MaterialPageRoute(builder: (_) => const ExercisePickerScreen()),
    );
    if (exercise == null) return;
    await ref
        .read(workoutRepositoryProvider)
        .addExercise(workoutId: detail.workout.id, exerciseId: exercise.id);
  }

  Future<void> _finish(
    BuildContext context,
    WidgetRef ref,
    WorkoutDetail detail,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.finishWorkoutConfirmTitle,
      body: l10n.finishWorkoutConfirmBody,
      confirmLabel: l10n.finishWorkout,
    );
    if (!confirmed || !context.mounted) return;

    await ref.read(workoutRepositoryProvider).finishWorkout(detail.workout.id);
    if (!context.mounted) return;
    _closeWithMessage(context, l10n.workoutSaved);
  }

  Future<void> _discard(
    BuildContext context,
    WidgetRef ref,
    WorkoutDetail detail,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.discardWorkoutConfirmTitle,
      body: l10n.discardWorkoutConfirmBody,
      confirmLabel: l10n.discard,
    );
    if (!confirmed || !context.mounted) return;

    await ref.read(workoutRepositoryProvider).discardWorkout(detail.workout.id);
    if (!context.mounted) return;
    _closeWithMessage(context, l10n.workoutDiscarded);
  }

  void _closeWithMessage(BuildContext context, String message) {
    // Grab the messenger before leaving: it belongs to the app, not this screen.
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Shows the current unit ("kg" / "lb"); tapping switches to the other one.
/// The choice is saved, so every screen uses it from now on.
class _WeightUnitToggle extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unit = ref.watch(weightUnitProvider);
    return Tooltip(
      message: unit == WeightUnit.kg ? l10n.switchToLb : l10n.switchToKg,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 40),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        onPressed: () =>
            ref.read(settingsRepositoryProvider).setWeightUnit(unit.other),
        child: Text(unit.label(l10n)),
      ),
    );
  }
}
