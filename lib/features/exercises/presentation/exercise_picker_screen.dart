import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/biggie.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/enums.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/utils/text_search.dart';
import '../../../l10n/app_localizations.dart';
import '../data/exercise_repository.dart';
import 'exercise_providers.dart';

/// Full-screen list to choose an exercise. Returns the chosen [Exercise]
/// with `Navigator.pop`, or null if the user goes back.
class ExercisePickerScreen extends ConsumerStatefulWidget {
  const ExercisePickerScreen({super.key});

  @override
  ConsumerState<ExercisePickerScreen> createState() =>
      _ExercisePickerScreenState();
}

class _ExercisePickerScreenState extends ConsumerState<ExercisePickerScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final exercises = ref.watch(exercisesProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          decoration: InputDecoration(
            hintText: l10n.searchExercises,
            border: InputBorder.none,
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
      ),
      body: switch (exercises) {
        AsyncData(:final value) => _buildList(context, value),
        AsyncError() => Center(
          child: BiggieMessage(
            mood: BiggieMood.outOfBreath,
            text: l10n.genericError,
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _buildList(BuildContext context, List<Exercise> all) {
    final l10n = AppLocalizations.of(context);
    final filtered = all.where((e) => matchesSearch(e.name, _query)).toList();

    // Group by muscle, keeping the enum order (chest, back, shoulders…).
    final groups = <MuscleGroup, List<Exercise>>{
      for (final muscle in MuscleGroup.values)
        muscle: [
          for (final e in filtered)
            if (e.muscleGroup == muscle) e,
        ],
    }..removeWhere((_, list) => list.isEmpty);

    return ListView(
      children: [
        if (_query.trim().isNotEmpty)
          ListTile(
            leading: const Icon(Icons.add),
            title: Text(l10n.createExerciseNamed(_query.trim())),
            onTap: () => _createExercise(context),
          ),
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.noExercisesFound, textAlign: TextAlign.center),
          ),
        for (final MapEntry(key: muscle, value: list) in groups.entries) ...[
          _SectionHeader(muscle.label(l10n)),
          for (final exercise in list)
            ListTile(
              title: Text(exercise.name),
              subtitle: Text(exercise.equipment.label(l10n)),
              onTap: () => Navigator.of(context).pop(exercise),
            ),
        ],
      ],
    );
  }

  Future<void> _createExercise(BuildContext context) async {
    final created = await showDialog<Exercise>(
      context: context,
      builder: (_) => _NewExerciseDialog(initialName: _query.trim()),
    );
    if (created != null && context.mounted) {
      Navigator.of(context).pop(created);
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

class _NewExerciseDialog extends ConsumerStatefulWidget {
  const _NewExerciseDialog({required this.initialName});

  final String initialName;

  @override
  ConsumerState<_NewExerciseDialog> createState() => _NewExerciseDialogState();
}

class _NewExerciseDialogState extends ConsumerState<_NewExerciseDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initialName);
  MuscleGroup _muscle = MuscleGroup.chest;
  Equipment _equipment = Equipment.bodyweight;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.newExerciseTitle),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.exerciseNameLabel),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? l10n.exerciseNameRequired
                  : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<MuscleGroup>(
              initialValue: _muscle,
              decoration: InputDecoration(labelText: l10n.muscleGroupLabel),
              items: [
                for (final m in MuscleGroup.values)
                  DropdownMenuItem(value: m, child: Text(m.label(l10n))),
              ],
              onChanged: (value) => setState(() => _muscle = value!),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Equipment>(
              initialValue: _equipment,
              decoration: InputDecoration(labelText: l10n.equipmentLabel),
              items: [
                for (final e in Equipment.values)
                  DropdownMenuItem(value: e, child: Text(e.label(l10n))),
              ],
              onChanged: (value) => setState(() => _equipment = value!),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final exercise = await ref
        .read(exerciseRepositoryProvider)
        .createCustom(
          name: _name.text,
          muscleGroup: _muscle,
          equipment: _equipment,
        );
    if (mounted) Navigator.of(context).pop(exercise);
  }
}
