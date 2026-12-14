import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../workouts/data/workout_models.dart';
import '../../domain/training_stats.dart';
import 'stat_tile.dart';

/// "Este mes · Racha · Mejor racha", computed from the history.
class TrainingStatsRow extends StatelessWidget {
  const TrainingStatsRow({
    super.key,
    required this.history,
    required this.today,
  });

  final List<WorkoutSummary> history;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final days = history.map((w) => w.startedAt);
    final streak = weeklyStreak(days, today);
    final thisMonth = workoutsInMonth(days, today.year, today.month);

    return Tooltip(
      message: l10n.streakHint,
      child: Row(
        children: [
          Expanded(
            child: StatTile(
              icon: Icons.calendar_month,
              value: '$thisMonth',
              label: l10n.statThisMonth,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StatTile(
              icon: Icons.local_fire_department,
              value: l10n.weeksCount(streak.current),
              label: l10n.statStreak,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StatTile(
              icon: Icons.emoji_events,
              value: l10n.weeksCount(streak.best),
              label: l10n.statBestStreak,
            ),
          ),
        ],
      ),
    );
  }
}
