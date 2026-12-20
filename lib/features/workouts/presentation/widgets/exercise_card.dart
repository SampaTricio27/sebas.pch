import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/enums.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../settings/data/settings_repository.dart';
import '../../../settings/presentation/settings_providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/workout_models.dart';
import '../../data/workout_repository.dart';
import 'set_editor_sheet.dart';
import 'timed_set_sheet.dart';
import 'set_row_layout.dart';

enum _CardAction { remove }

/// One exercise of the workout in progress, with its table of sets.
class ExerciseCard extends ConsumerStatefulWidget {
  const ExerciseCard({super.key, required this.item});

  final WorkoutExerciseDetail item;

  @override
  ConsumerState<ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends ConsumerState<ExerciseCard> {
  /// Sets swiped away but maybe not yet gone from the database stream.
  /// A Dismissible must leave the screen immediately, so we hide it here
  /// until the stream catches up.
  final _hiddenSetIds = <String>{};

  WorkoutRepository get _repo => ref.read(workoutRepositoryProvider);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final item = widget.item;
    final sets = [
      for (final s in item.sets)
        if (!_hiddenSetIds.contains(s.id)) s,
    ];
    final (col2, col3) = setColumnTitles(
      l10n,
      item.exercise.tracking,
      ref.watch(weightUnitProvider),
    );

    return Card.filled(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(
                item.exercise.name,
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                [
                  item.exercise.muscleGroup.label(l10n),
                  if (item.entry.targetSets case final sets?)
                    // Time and cardio targets have no reps (0–0).
                    (item.entry.targetRepsMax ?? 0) == 0
                        ? l10n.targetSetsOnly(sets)
                        : l10n.targetSetsReps(
                            sets,
                            item.entry.targetRepsMin ?? 0,
                            item.entry.targetRepsMax ?? 0,
                          ),
                ].join(' · '),
              ),
              trailing: PopupMenuButton<_CardAction>(
                onSelected: (_) => _repo.removeExercise(item.entry.id),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: _CardAction.remove,
                    child: Text(l10n.removeExercise),
                  ),
                ],
              ),
            ),
            if (sets.isNotEmpty) ...[
              SetRowLayout(
                number: Text(l10n.setColumn),
                weight: Text(col2),
                reps: Text(col3),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              for (final set in sets) _buildSetRow(context, set),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Icons.add),
                label: Text(l10n.addSet),
                onPressed: () => _addSet(context, sets),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSetRow(BuildContext context, ExerciseSet set) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (col2, col3) = setCells(
      set,
      widget.item.exercise.tracking,
      ref.watch(weightUnitProvider),
    );

    return Dismissible(
      key: ValueKey(set.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: theme.colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: Icon(Icons.delete, color: theme.colorScheme.onErrorContainer),
      ),
      onDismissed: (_) => _deleteSet(context, set),
      child: InkWell(
        onTap: () => _editSet(context, set),
        child: SetRowLayout(
          number: Text(set.isWarmup ? l10n.warmupShort : '${set.setNumber}'),
          weight: Text(col2),
          reps: Text(col3),
          style: theme.textTheme.titleMedium,
        ),
      ),
    );
  }

  bool get _isTimed =>
      widget.item.exercise.tracking != ExerciseTracking.weightReps;
  bool get _isCardio =>
      widget.item.exercise.tracking == ExerciseTracking.cardio;

  Future<void> _addSet(BuildContext context, List<ExerciseSet> sets) async {
    // Most people repeat the previous set: start from its values.
    final previous = sets.isEmpty ? null : sets.last;
    if (_isTimed) {
      final result = await showTimedSetEditor(
        context,
        isCardio: _isCardio,
        // First time: 20 min of cardio or 30 s of plank.
        durationSeconds: previous?.durationSeconds ?? (_isCardio ? 1200 : 30),
        distanceKm: previous?.distanceKm,
      );
      if (result case SaveTimedSet(:final durationSeconds, :final distanceKm)) {
        await _repo.addSet(
          workoutExerciseId: widget.item.entry.id,
          reps: 0,
          durationSeconds: durationSeconds,
          distanceKm: distanceKm,
        );
      }
      return;
    }
    final result = await showSetEditor(
      context,
      // First set: start from the bottom of the routine's target range.
      reps: previous?.reps ?? widget.item.entry.targetRepsMin ?? 10,
      weightKg: previous?.weightKg ?? 0,
      unit: ref.read(weightUnitProvider),
      onUnitChanged: _saveUnit,
    );
    if (result case SaveSet(:final reps, :final weightKg, :final isWarmup)) {
      await _repo.addSet(
        workoutExerciseId: widget.item.entry.id,
        reps: reps,
        weightKg: weightKg,
        isWarmup: isWarmup,
      );
    }
  }

  Future<void> _editSet(BuildContext context, ExerciseSet set) async {
    final result = _isTimed
        ? await showTimedSetEditor(
            context,
            isCardio: _isCardio,
            durationSeconds: set.durationSeconds ?? 0,
            distanceKm: set.distanceKm,
            setNumber: set.setNumber,
          )
        : await showSetEditor(
            context,
            reps: set.reps,
            weightKg: set.weightKg,
            unit: ref.read(weightUnitProvider),
            onUnitChanged: _saveUnit,
            isWarmup: set.isWarmup,
            setNumber: set.setNumber,
          );
    if (!context.mounted) return;
    switch (result) {
      case SaveSet(:final reps, :final weightKg, :final isWarmup):
        await _repo.updateSet(
          set.id,
          reps: reps,
          weightKg: weightKg,
          isWarmup: isWarmup,
        );
      case SaveTimedSet(:final durationSeconds, :final distanceKm):
        await _repo.updateSet(
          set.id,
          durationSeconds: Value(durationSeconds),
          distanceKm: Value(distanceKm),
        );
      case DeleteSet():
        await _deleteSet(context, set);
      case null:
        break; // closed without changes
    }
  }

  void _saveUnit(WeightUnit unit) =>
      ref.read(settingsRepositoryProvider).setWeightUnit(unit);

  Future<void> _deleteSet(BuildContext context, ExerciseSet set) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context).setDeleted;
    setState(() => _hiddenSetIds.add(set.id));
    await _repo.deleteSet(set.id);
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
