import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/biggie.dart';

import '../../../core/l10n/enum_labels.dart';
import '../../../core/utils/duration_format.dart';
import '../../../core/utils/number_format.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/database/enums.dart';
import '../../../core/utils/weight_units.dart';
import '../../settings/presentation/settings_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../workouts/data/workout_models.dart';
import '../../workouts/data/workout_repository.dart';
import '../../analysis/presentation/analysis_providers.dart';
import '../../analysis/presentation/widgets/workout_analysis_card.dart';
import '../../routines/domain/routine_from_workout.dart';
import '../../routines/presentation/routine_providers.dart';
import '../../routines/presentation/save_as_routine_dialog.dart';
import '../../workouts/presentation/start_planned_workout.dart';
import '../../workouts/presentation/widgets/set_row_layout.dart';
import 'history_providers.dart';
import 'widgets/stat_tile.dart';

enum _MenuAction { delete }

/// Read-only view of a past workout.
class WorkoutDetailScreen extends ConsumerWidget {
  const WorkoutDetailScreen({super.key, required this.workoutId});

  final String workoutId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(workoutDetailProvider(workoutId)).value;
    // Needed by «Guardar como rutina» (add a day to the active routine).
    ref.watch(activeRoutineProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(detail?.workout.name ?? l10n.workoutDefaultName),
        actions: [
          PopupMenuButton<_MenuAction>(
            onSelected: (_) => _delete(context, ref),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _MenuAction.delete,
                child: Text(l10n.deleteWorkout),
              ),
            ],
          ),
        ],
      ),
      body: detail == null
          ? const SizedBox.shrink()
          : _buildBody(context, ref, detail, ref.watch(weightUnitProvider)),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    WorkoutDetail detail,
    WeightUnit unit,
  ) {
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final workout = detail.workout;
    final started = workout.startedAt.toLocal();
    final duration = (workout.endedAt ?? DateTime.now().toUtc()).difference(
      workout.startedAt,
    );

    final allSets = [for (final e in detail.exercises) ...e.sets];
    final volume = allSets
        .where((s) => !s.isWarmup)
        .fold<double>(0, (total, s) => total + s.weightKg * s.reps);

    final analysis = ref.watch(workoutAnalysisProvider(workoutId));
    final record = (analysis?.recordCount ?? 0) > 0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      children: [
        // Biggie is the star of the summary: «¡Racha!» with a record,
        // otherwise «¡Vamos!».
        if (!detail.isInProgress && detail.exercises.isNotEmpty) ...[
          Center(
            child: Biggie(
              mood: record ? BiggieMood.streak : BiggieMood.letsGo,
              size: 160,
            ),
          ),
          Text(
            record ? l10n.biggieNewRecord : l10n.biggieWorkoutDone,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
        ],
        Text(
          '${material.formatFullDate(started)} · '
          '${material.formatTimeOfDay(TimeOfDay.fromDateTime(started))}',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatTile(
                value: formatDurationShort(duration),
                label: l10n.durationLabel,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatTile(
                value: '${allSets.length}',
                label: l10n.setsLabel,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatTile(
                value: l10n.volumeValue(
                  formatThousands(unit.fromKg(volume)),
                  unit.label(l10n),
                ),
                label: l10n.volumeLabel,
              ),
            ),
          ],
        ),
        // Do it again, or keep it as a routine day, without looking for
        // the exercises one by one.
        if (detail.exercises.isNotEmpty && !detail.isInProgress) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.replay),
                  label: Text(l10n.repeatWorkout),
                  onPressed: () => startPlannedWorkout(
                    context,
                    ref,
                    name: workout.name,
                    routineDayId: workout.routineDayId,
                    exercises: plannedFromWorkout(detail),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: Text(l10n.saveRoutineButton),
                  onPressed: () => saveWorkoutAsRoutine(
                    context,
                    ref,
                    detail,
                    defaultDayName: l10n.workoutDefaultName,
                  ),
                ),
              ),
            ],
          ),
        ],
        if (analysis != null &&
            analysis.exercises.any((e) => e.insights.isNotEmpty))
          WorkoutAnalysisCard(analysis: analysis, unit: unit),
        const SizedBox(height: 8),
        if (detail.exercises.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.noExercisesYet, textAlign: TextAlign.center),
          ),
        for (final item in detail.exercises)
          Card.filled(
            margin: const EdgeInsets.only(top: 8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListTile(
                    title: Text(item.exercise.name),
                    subtitle: Text(item.exercise.muscleGroup.label(l10n)),
                  ),
                  if (item.sets.isNotEmpty)
                    SetRowLayout(
                      number: Text(l10n.setColumn),
                      weight: Text(
                        setColumnTitles(l10n, item.exercise.tracking, unit).$1,
                      ),
                      reps: Text(
                        setColumnTitles(l10n, item.exercise.tracking, unit).$2,
                      ),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  for (final set in item.sets)
                    SetRowLayout(
                      number: Text(
                        set.isWarmup ? l10n.warmupShort : '${set.setNumber}',
                      ),
                      weight: Text(
                        setCells(set, item.exercise.tracking, unit).$1,
                      ),
                      reps: Text(
                        setCells(set, item.exercise.tracking, unit).$2,
                      ),
                      style: theme.textTheme.titleMedium,
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.deleteWorkoutConfirmTitle,
      body: l10n.deleteWorkoutConfirmBody,
      confirmLabel: l10n.delete,
    );
    if (!confirmed || !context.mounted) return;

    // Soft delete, same as discarding: it disappears but can be synced.
    await ref.read(workoutRepositoryProvider).discardWorkout(workoutId);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(l10n.workoutDeleted)));
  }
}
