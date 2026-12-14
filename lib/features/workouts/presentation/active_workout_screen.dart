import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/elapsed_time_text.dart';
import '../../../l10n/app_localizations.dart';
import '../data/workout_models.dart';
import '../data/workout_repository.dart';
import 'workout_providers.dart';

enum _MenuAction { discard }

/// The workout in progress. For now it shows the stopwatch, the list of
/// exercises and the finish/discard actions; adding exercises and sets
/// comes in the next step.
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
              children: [
                for (final item in detail.exercises)
                  ListTile(
                    title: Text(item.exercise.name),
                    subtitle: Text(l10n.setsCount(item.sets.length)),
                  ),
              ],
            ),
    );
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
