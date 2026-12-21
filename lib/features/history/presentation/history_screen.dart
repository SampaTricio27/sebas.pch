import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/biggie.dart';

import '../../../l10n/app_localizations.dart';
import '../../workouts/data/workout_models.dart';
import '../domain/training_stats.dart';
import '../../progress/presentation/progress_view.dart';
import '../../settings/presentation/settings_providers.dart';
import 'history_providers.dart';
import 'widgets/training_calendar.dart';
import 'widgets/training_stats_row.dart';
import 'widgets/workout_summary_tile.dart';
import 'workout_detail_screen.dart';

/// Two tabs: «Calendario» (stats, trained days, past workouts) and
/// «Progreso» (charts).
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key, this.clock = DateTime.now});

  /// Injected so tests can fix "today".
  final DateTime Function() clock;

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  late DateTime _month = widget.clock();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final history = ref.watch(historyProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.navHistory),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.historyTabCalendar),
              Tab(text: l10n.historyTabProgress),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            switch (history) {
              AsyncData(:final value) => _buildContent(context, value),
              AsyncError() => Center(
                child: BiggieMessage(
                  mood: BiggieMood.outOfBreath,
                  text: l10n.genericError,
                ),
              ),
              _ => const Center(child: CircularProgressIndicator()),
            },
            const ProgressView(),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<WorkoutSummary> history) {
    final l10n = AppLocalizations.of(context);
    final today = widget.clock();
    final trainedDays = {for (final w in history) dateOnly(w.startedAt)};

    final selected = _selectedDay;
    final visible = [
      for (final w in history)
        if (selected != null
            ? dateOnly(w.startedAt) == selected
            : dateOnly(w.startedAt).year == _month.year &&
                  dateOnly(w.startedAt).month == _month.month)
          w,
    ];

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TrainingStatsRow(history: history, today: today),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: TrainingCalendar(
            month: _month,
            today: today,
            trainedDays: trainedDays,
            selectedDay: selected,
            onMonthChanged: (month) => setState(() {
              _month = month;
              _selectedDay = null;
            }),
            // Tap a day to filter the list; tap it again to see the month.
            onDayTapped: (day) => setState(() {
              _selectedDay = day == _selectedDay ? null : day;
            }),
          ),
        ),
        const Divider(height: 32),
        if (history.isEmpty)
          BiggieMessage(text: l10n.historyEmpty)
        else if (visible.isEmpty)
          _Message(
            selected != null
                ? l10n.noWorkoutsThisDay
                : l10n.noWorkoutsThisMonth,
          ),
        for (final summary in visible)
          WorkoutSummaryTile(
            summary: summary,
            unit: ref.watch(weightUnitProvider),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => WorkoutDetailScreen(workoutId: summary.id),
              ),
            ),
          ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}
