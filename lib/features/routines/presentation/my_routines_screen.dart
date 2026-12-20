import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/confirm_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../data/routine_models.dart';
import '../data/routine_repository.dart';
import 'routine_providers.dart';

enum _RoutineAction { use, delete }

/// Every saved routine: tap one to use it again. Old routines are never
/// lost when the user creates a new one.
class MyRoutinesScreen extends ConsumerWidget {
  const MyRoutinesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final routines = ref.watch(routinesProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myRoutines)),
      body: switch (routines) {
        null => const SizedBox.shrink(),
        [] => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.noSavedRoutines, textAlign: TextAlign.center),
          ),
        ),
        _ => ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            for (final item in routines)
              ListTile(
                minTileHeight: 64,
                leading: Icon(
                  item.routine.isActive
                      ? Icons.check_circle
                      : Icons.fitness_center,
                  color: item.routine.isActive
                      ? theme.colorScheme.primary
                      : null,
                ),
                title: Text(item.routine.name),
                subtitle: Text(
                  [
                    l10n.routineDayCount(item.dayCount),
                    if (item.routine.isActive) l10n.routineInUse,
                  ].join(' · '),
                ),
                onTap: item.routine.isActive
                    ? null
                    : () => _use(context, ref, item),
                trailing: PopupMenuButton<_RoutineAction>(
                  onSelected: (action) => switch (action) {
                    _RoutineAction.use => _use(context, ref, item),
                    _RoutineAction.delete => _delete(context, ref, item),
                  },
                  itemBuilder: (_) => [
                    if (!item.routine.isActive)
                      PopupMenuItem(
                        value: _RoutineAction.use,
                        child: Text(l10n.useRoutine),
                      ),
                    PopupMenuItem(
                      value: _RoutineAction.delete,
                      child: Text(l10n.deleteRoutine),
                    ),
                  ],
                ),
              ),
          ],
        ),
      },
    );
  }

  Future<void> _use(
    BuildContext context,
    WidgetRef ref,
    RoutineSummary item,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(routineRepositoryProvider).activateRoutine(item.routine.id);
    if (!context.mounted) return;
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.routineActivated(item.routine.name))),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    RoutineSummary item,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.deleteRoutineConfirmTitle(item.routine.name),
      body: l10n.deleteRoutineConfirmBody,
      confirmLabel: l10n.delete,
    );
    if (!confirmed) return;
    await ref.read(routineRepositoryProvider).deleteRoutine(item.routine.id);
  }
}
