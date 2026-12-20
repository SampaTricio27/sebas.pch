import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../workouts/data/workout_models.dart';
import '../data/routine_models.dart';
import '../data/routine_repository.dart';
import '../domain/routine_from_workout.dart';
import 'routine_providers.dart';

/// Asks for a name and saves [detail] as a routine day: added to the active
/// routine, or as the first day of a new routine.
Future<void> saveWorkoutAsRoutine(
  BuildContext context,
  WidgetRef ref,
  WorkoutDetail detail, {
  required String defaultDayName,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  // The screen that calls this must watch activeRoutineProvider: Riverpod
  // pauses providers nobody listens to, so reading it here would be empty.
  final active = ref.read(activeRoutineProvider).value;

  final choice = await showDialog<_SaveChoice>(
    context: context,
    builder: (_) => _SaveAsRoutineDialog(
      dayName: detail.workout.name ?? defaultDayName,
      activeRoutineName: active?.routine.name,
    ),
  );
  if (choice == null) return;

  final repo = ref.read(routineRepositoryProvider);
  final day = routineDayFromWorkout(detail, name: choice.dayName);
  final String savedIn;
  if (choice.newRoutineName case final routineName?) {
    await repo.saveRoutine(RoutineDraft(name: routineName, days: [day]));
    savedIn = routineName;
  } else {
    await repo.addDay(active!.routine.id, day);
    savedIn = active.routine.name;
  }
  messenger.showSnackBar(
    SnackBar(content: Text(l10n.routineDaySaved(savedIn))),
  );
}

/// What the user chose. [newRoutineName] null = add to the active routine.
typedef _SaveChoice = ({String dayName, String? newRoutineName});

class _SaveAsRoutineDialog extends StatefulWidget {
  const _SaveAsRoutineDialog({required this.dayName, this.activeRoutineName});

  final String dayName;
  final String? activeRoutineName;

  @override
  State<_SaveAsRoutineDialog> createState() => _SaveAsRoutineDialogState();
}

class _SaveAsRoutineDialogState extends State<_SaveAsRoutineDialog> {
  late final _dayName = TextEditingController(text: widget.dayName);
  TextEditingController? _routineName;

  /// Without an active routine, the only option is a new one.
  late var _addToActive = widget.activeRoutineName != null;

  @override
  void dispose() {
    _dayName.dispose();
    _routineName?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    _routineName ??= TextEditingController(text: l10n.defaultRoutineName);
    final canSave =
        _dayName.text.trim().isNotEmpty &&
        (_addToActive || _routineName!.text.trim().isNotEmpty);

    return AlertDialog(
      title: Text(l10n.saveAsRoutine),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _dayName,
            maxLength: 100,
            decoration: InputDecoration(labelText: l10n.routineDayNameLabel),
            onChanged: (_) => setState(() {}),
          ),
          if (widget.activeRoutineName case final name?)
            RadioGroup<bool>(
              groupValue: _addToActive,
              onChanged: (v) => setState(() => _addToActive = v!),
              child: Column(
                children: [
                  RadioListTile<bool>(
                    contentPadding: EdgeInsets.zero,
                    value: true,
                    title: Text(l10n.addToRoutineOption(name)),
                  ),
                  RadioListTile<bool>(
                    contentPadding: EdgeInsets.zero,
                    value: false,
                    title: Text(l10n.newRoutineOption),
                  ),
                ],
              ),
            ),
          if (!_addToActive)
            TextField(
              controller: _routineName,
              maxLength: 100,
              decoration: InputDecoration(labelText: l10n.routineNameLabel),
              onChanged: (_) => setState(() {}),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(64, 40)),
          onPressed: canSave
              ? () => Navigator.of(context).pop<_SaveChoice>((
                  dayName: _dayName.text.trim(),
                  newRoutineName: _addToActive
                      ? null
                      : _routineName!.text.trim(),
                ))
              : null,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
