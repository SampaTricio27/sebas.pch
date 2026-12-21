import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/biggie.dart';

import '../../../core/database/enums.dart';
import '../../../core/widgets/choice_card.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../../nutrition/data/profile_repository.dart';
import '../../nutrition/presentation/nutrition_providers.dart';
import '../../nutrition/presentation/profile_questionnaire_screen.dart';
import '../data/routine_models.dart';
import '../data/routine_repository.dart';
import '../domain/routine_generator.dart';
import 'my_routines_screen.dart';
import 'routine_drafts.dart';
import 'routine_providers.dart';
import 'start_routine_day.dart';
import 'widgets/routine_day_card.dart';

enum _MenuAction { change, myRoutines }

/// The active routine, or the options to create one.
class RoutineScreen extends ConsumerStatefulWidget {
  const RoutineScreen({super.key});

  @override
  ConsumerState<RoutineScreen> createState() => _RoutineScreenState();
}

class _RoutineScreenState extends ConsumerState<RoutineScreen> {
  /// True while choosing a new routine to replace the current one.
  var _changing = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final routine = ref.watch(activeRoutineProvider);
    final current = routine.value;
    final showCreator = current == null || _changing;

    return Scaffold(
      appBar: AppBar(
        // Small Biggie next to the title; without a routine he is big in
        // the empty state instead (one Biggie per screen).
        title: showCreator
            ? Text(current?.routine.name ?? l10n.navRoutine)
            : Row(
                children: [
                  const Biggie(mood: BiggieMood.ready, size: 40),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      current.routine.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
        leading: _changing
            ? BackButton(onPressed: () => setState(() => _changing = false))
            : null,
        actions: [
          PopupMenuButton<_MenuAction>(
            onSelected: (action) => switch (action) {
              _MenuAction.change => setState(() => _changing = true),
              _MenuAction.myRoutines => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const MyRoutinesScreen(),
                ),
              ),
            },
            itemBuilder: (_) => [
              if (!showCreator)
                PopupMenuItem(
                  value: _MenuAction.change,
                  child: Text(l10n.changeRoutine),
                ),
              PopupMenuItem(
                value: _MenuAction.myRoutines,
                child: Text(l10n.myRoutines),
              ),
            ],
          ),
        ],
      ),
      body: switch (routine) {
        AsyncError() => Center(
          child: BiggieMessage(
            mood: BiggieMood.outOfBreath,
            text: l10n.genericError,
          ),
        ),
        AsyncLoading() => const Center(child: CircularProgressIndicator()),
        _ when showCreator => _RoutineCreator(
          onCreate: _create,
          showBiggie: current == null,
        ),
        _ => _RoutineView(routine: current),
      },
    );
  }

  Future<void> _create(RoutineRequest request, String name) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final planned = generateRoutine(request);
    await ref
        .read(routineRepositoryProvider)
        .saveRoutine(buildRoutineDraft(planned, name: name, l10n: l10n));
    if (!mounted) return;
    setState(() => _changing = false);
    messenger.showSnackBar(SnackBar(content: Text(l10n.routineSaved)));
  }
}

/// "Create my routine" (from the profile) plus the ready-made ones.
class _RoutineCreator extends ConsumerWidget {
  const _RoutineCreator({required this.onCreate, this.showBiggie = false});

  final Future<void> Function(RoutineRequest request, String name) onCreate;

  /// True when there is no routine yet (empty state).
  final bool showBiggie;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final snapshot = ref.watch(profileProvider).value;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (showBiggie)
          const Center(child: Biggie(mood: BiggieMood.ready, size: 160)),
        Text(l10n.routineEmptyBody, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: const Icon(Icons.auto_awesome),
          label: Text(
            snapshot == null
                ? l10n.createRoutineNeedsProfile
                : l10n.createMyRoutine,
          ),
          onPressed: () => snapshot == null
              ? Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ProfileQuestionnaireScreen(),
                  ),
                )
              : _createFromProfile(snapshot, l10n),
        ),
        const SizedBox(height: 24),
        Text(l10n.presetsTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final preset in routinePresets)
          ChoiceCard(
            title: preset.title(l10n),
            description: preset.description(l10n),
            selected: false,
            onTap: () => onCreate(preset.request, preset.title(l10n)),
          ),
      ],
    );
  }

  Future<void> _createFromProfile(
    ProfileSnapshot snapshot,
    AppLocalizations l10n,
  ) {
    final profile = snapshot.profile;
    final request = RoutineRequest(
      goal: profile.goal,
      experience: profile.experience,
      daysPerWeek: profile.trainingDaysPerWeek,
      location: profile.trainingLocation,
    );
    final days = generateRoutine(request).days.length;
    return onCreate(request, profileRoutineName(request, days, l10n));
  }
}

class _RoutineView extends ConsumerWidget {
  const _RoutineView({required this.routine});

  final RoutineDetail routine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final next = ref.watch(nextRoutineDayProvider);
    final profile = ref.watch(profileProvider).value?.profile;

    // Explain why there are fewer days than the user asked for.
    final capped =
        profile != null &&
        profile.experience == ExperienceLevel.beginner &&
        profile.trainingDaysPerWeek > routine.days.length &&
        profile.trainingDaysPerWeek > 4;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (capped)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  color: Theme.of(context).colorScheme.tertiary,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(l10n.daysCappedNote)),
              ],
            ),
          ),
        // The next day first, then the rest in order.
        for (final day in [
          ?next,
          ...routine.days.where((d) => d.day.id != next?.day.id),
        ])
          RoutineDayCard(
            day: day,
            highlighted: day.day.id == next?.day.id,
            onStart: () => startRoutineDay(context, ref, day),
            // A routine always keeps at least one day.
            onRemove: routine.days.length > 1
                ? () => _removeDay(context, ref, day)
                : null,
          ),
      ],
    );
  }

  Future<void> _removeDay(
    BuildContext context,
    WidgetRef ref,
    RoutineDayDetail day,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.removeDayConfirmTitle(day.day.name),
      body: l10n.removeDayConfirmBody,
      confirmLabel: l10n.remove,
    );
    if (!confirmed) return;
    await ref.read(routineRepositoryProvider).removeDay(day.day.id);
  }
}
