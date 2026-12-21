import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/biggie.dart';

import '../../../core/theme/app_theme.dart';

import '../../../l10n/app_localizations.dart';
import '../../history/domain/training_stats.dart';
import '../../history/presentation/history_providers.dart';
import '../../history/presentation/widgets/training_stats_row.dart';
import '../../routines/data/routine_models.dart';
import '../../routines/presentation/routine_providers.dart';
import '../../routines/presentation/start_routine_day.dart';
import '../../routines/presentation/widgets/routine_day_card.dart';
import '../../workouts/data/workout_models.dart';
import '../../workouts/data/workout_repository.dart';
import '../domain/home_greeting.dart';
import '../../workouts/presentation/active_workout_screen.dart';
import '../../workouts/presentation/workout_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final activeWorkout = ref.watch(activeWorkoutProvider);
    final history = ref.watch(historyProvider).value ?? const [];
    final nextDay = ref.watch(nextRoutineDayProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: SafeArea(
        child: switch (activeWorkout) {
          // Fills the screen (buttons at the bottom) but scrolls when the
          // content is taller than a small phone.
          AsyncData(:final value) => CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (history.isNotEmpty)
                        TrainingStatsRow(
                          history: history,
                          today: DateTime.now(),
                        ),
                      const Spacer(),
                      ..._greeting(context, value, history, nextDay),
                      const SizedBox(height: 16),
                      if (value == null && nextDay != null) ...[
                        RoutineDayCard(
                          day: nextDay,
                          highlighted: true,
                          onStart: () => startRoutineDay(context, ref, nextDay),
                        ),
                        // With a routine, a free workout is the secondary option.
                        FilledButton.tonalIcon(
                          style: AppTheme.tertiaryButton(
                            Theme.of(context).colorScheme,
                          ),
                          icon: const Icon(Icons.fitness_center),
                          label: Text(l10n.freeWorkout),
                          onPressed: () => _openWorkout(context, ref),
                        ),
                      ] else
                        FilledButton.icon(
                          icon: Icon(
                            value == null
                                ? Icons.fitness_center
                                : Icons.play_arrow,
                          ),
                          label: Text(
                            value == null
                                ? l10n.startWorkout
                                : l10n.continueWorkout,
                          ),
                          onPressed: () => _openWorkout(context, ref),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          AsyncError() => Center(
            child: BiggieMessage(
              mood: BiggieMood.outOfBreath,
              text: l10n.genericError,
            ),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  /// Biggie and his line, chosen by [homeGreeting].
  List<Widget> _greeting(
    BuildContext context,
    WorkoutDetail? active,
    List<WorkoutSummary> history,
    RoutineDayDetail? nextDay,
  ) {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final days = [for (final w in history) w.startedAt.toLocal()];
    final greeting = homeGreeting(
      workoutInProgress: active != null,
      trainingDays: days,
      now: now,
      hasNextDay: nextDay != null,
    );
    final (mood, text) = switch (greeting) {
      HomeGreeting.inProgress => (
        BiggieMood.ready,
        l10n.workoutInProgressSince(
          MaterialLocalizations.of(context).formatTimeOfDay(
            TimeOfDay.fromDateTime(active!.workout.startedAt.toLocal()),
          ),
        ),
      ),
      HomeGreeting.missedYou => (BiggieMood.outOfBreath, l10n.biggieHomeMissed),
      HomeGreeting.streak => (
        BiggieMood.streak,
        l10n.biggieHomeStreak(weeklyStreak(days, now).current),
      ),
      HomeGreeting.nextDay => (
        BiggieMood.ready,
        l10n.biggieHomeNextDay(nextDay!.day.name),
      ),
      HomeGreeting.ready => (BiggieMood.ready, l10n.homeNoWorkoutHint),
    };
    return [
      Center(child: Biggie(mood: mood, size: 88)),
      Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    ];
  }

  /// Starts a workout (or resumes the one in progress) and opens it.
  Future<void> _openWorkout(BuildContext context, WidgetRef ref) async {
    await ref.read(workoutRepositoryProvider).startWorkout();
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ActiveWorkoutScreen()),
    );
  }
}
