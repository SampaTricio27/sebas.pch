import 'package:material_ui/material_ui.dart';

import '../../../../core/database/enums.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/utils/duration_format.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../core/utils/weight_units.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../progress/domain/progress.dart';
import '../../domain/workout_analysis.dart';

/// "Cómo te fue": records, comparison with last time and what to do next.
class WorkoutAnalysisCard extends StatelessWidget {
  const WorkoutAnalysisCard({
    super.key,
    required this.analysis,
    required this.unit,
  });

  final WorkoutAnalysis analysis;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final withInsights = analysis.exercises
        .where((e) => e.insights.isNotEmpty)
        .toList();

    final summary = [
      if (analysis.comparableCount > 0)
        l10n.analysisImproved(analysis.improvedCount, analysis.comparableCount),
      if (analysis.recordCount > 0) l10n.analysisRecords(analysis.recordCount),
    ].join(' · ');

    return Card.outlined(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.insights, color: scheme.primary),
                const SizedBox(width: 8),
                Text(l10n.analysisTitle, style: theme.textTheme.titleMedium),
              ],
            ),
            if (summary.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(summary, style: theme.textTheme.bodyLarge),
            ],
            for (final e in withInsights) ...[
              const SizedBox(height: 12),
              Text(e.exercise.exercise.name, style: theme.textTheme.labelLarge),
              for (final insight in e.insights)
                _InsightRow(
                  icon: _iconOf(insight),
                  color: _colorOf(insight, scheme),
                  text: _textOf(insight, l10n),
                ),
            ],
            const SizedBox(height: 12),
            Text(
              l10n.analysisFooter,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconOf(Insight insight) => switch (insight) {
    FirstTime() => Icons.flag_outlined,
    NewRecord() => Icons.emoji_events,
    ComparedToLast(trend: > 0) => Icons.trending_up,
    ComparedToLast(trend: 0) => Icons.trending_flat,
    ComparedToLast() => Icons.trending_down,
    IncreaseWeight() || MakeItHarder() => Icons.arrow_upward,
    MissedSets() => Icons.info_outline,
  };

  Color? _colorOf(Insight insight, ColorScheme scheme) => switch (insight) {
    NewRecord() => scheme.tertiary,
    ComparedToLast(trend: > 0) ||
    IncreaseWeight() ||
    MakeItHarder() => scheme.primary,
    _ => scheme.onSurfaceVariant,
  };

  String _textOf(Insight insight, AppLocalizations l10n) => switch (insight) {
    FirstTime() => l10n.insightFirstTime,
    NewRecord(:final best, :final metric) => l10n.insightRecord(
      _setText(best, metric, l10n),
    ),
    ComparedToLast(trend: > 0) && final c => l10n.insightBetter(
      _diffText(c, l10n),
    ),
    ComparedToLast(trend: 0) && final c => l10n.insightSame(
      _setText(c.today, c.metric, l10n),
    ),
    ComparedToLast() && final c => l10n.insightWorse(
      _setText(c.last, c.metric, l10n),
    ),
    IncreaseWeight(:final reps, :final weightKg) => l10n.insightIncreaseWeight(
      reps,
      _weight(_nextWeight(weightKg), l10n),
    ),
    MakeItHarder(:final reps) => l10n.insightMakeItHarder(reps),
    MissedSets(:final done, :final target) => l10n.insightMissedSets(
      done,
      target,
    ),
  };

  /// Today's weight rounded to the plates' step, plus one step
  /// (60 kg → 62,5 kg; 135 lb → 140 lb).
  double _nextWeight(double kg) {
    final shown = unit.fromKg(kg);
    final rounded = (shown / unit.step).round() * unit.step;
    return rounded + unit.step;
  }

  /// [value] is already in the user's unit.
  String _weight(double value, AppLocalizations l10n) =>
      l10n.weightWithUnit(formatWeight(value), unit.label(l10n));

  String _setText(SetRecord set, ProgressMetric metric, AppLocalizations l10n) {
    return switch (metric) {
      ProgressMetric.weight => l10n.setWeightReps(
        _weight(unit.fromKg(set.weightKg), l10n),
        set.reps,
      ),
      ProgressMetric.reps => l10n.repsValue('${set.reps}'),
      ProgressMetric.duration => formatRest(set.durationSeconds ?? 0),
      ProgressMetric.distance => l10n.kmValue(
        formatWeight(set.distanceKm ?? 0),
      ),
    };
  }

  String _diffText(ComparedToLast c, AppLocalizations l10n) {
    final text = switch (c.metric) {
      ProgressMetric.weight when c.delta == 0 => l10n.repsValue(
        '${c.repsDelta}',
      ),
      ProgressMetric.weight => _weight(unit.fromKg(c.delta), l10n),
      ProgressMetric.reps => l10n.repsValue(formatWeight(c.delta)),
      ProgressMetric.duration => formatRest(c.delta.round()),
      ProgressMetric.distance => l10n.kmValue(formatWeight(c.delta)),
    };
    return '+$text';
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
