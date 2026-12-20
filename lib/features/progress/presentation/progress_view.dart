import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/enum_labels.dart';
import '../../../core/utils/weight_units.dart';
import '../../settings/presentation/settings_providers.dart';
import '../../../core/utils/duration_format.dart';
import '../../../core/utils/number_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../workouts/data/workout_models.dart';
import '../domain/progress.dart';
import 'progress_providers.dart';
import 'widgets/progress_chart.dart';

/// Progress charts: body weight and the best set of each exercise.
class ProgressView extends ConsumerWidget {
  const ProgressView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        _BodyWeightCard(),
        SizedBox(height: 12),
        _ExerciseProgressCard(),
      ],
    );
  }
}

/// "+2,5" / "−1,2" (a real minus sign, easier to read than a hyphen).
String _signed(double value) {
  final text = formatWeight(value.abs());
  if (value > 0) return '+$text';
  if (value < 0) return '−$text';
  return text;
}

String _semantics(
  BuildContext context,
  List<ProgressPoint> points,
  String Function(double) format,
) {
  return AppLocalizations.of(context)
      .chartSemantics(format(points.first.value), format(points.last.value));
}

class _CardTitle extends StatelessWidget {
  const _CardTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: Theme.of(context).textTheme.titleLarge);
}

class _BodyWeightCard extends ConsumerWidget {
  const _BodyWeightCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final points = ref.watch(weightProgressProvider).value ?? const [];
    String kg(double v) => l10n.kgValue(formatWeight(v));

    return Card.filled(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CardTitle(l10n.bodyWeightTitle),
            const SizedBox(height: 4),
            if (points.isEmpty)
              Text(l10n.bodyWeightEmpty)
            else ...[
              Text(kg(points.last.value), style: theme.textTheme.headlineSmall),
              if (points.length == 1)
                Text(l10n.bodyWeightOnePoint)
              else ...[
                Text(
                  l10n.changeSince(
                    l10n.kgValue(_signed(changeOf(points))),
                    MaterialLocalizations.of(context)
                        .formatShortMonthDay(points.first.date.toLocal()),
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                ProgressChart(
                  points: points,
                  formatValue: formatWeight,
                  semanticLabel: _semantics(context, points, kg),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ExerciseProgressCard extends ConsumerStatefulWidget {
  const _ExerciseProgressCard();

  @override
  ConsumerState<_ExerciseProgressCard> createState() =>
      _ExerciseProgressCardState();
}

class _ExerciseProgressCardState extends ConsumerState<_ExerciseProgressCard> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final trained = ref.watch(trainedExercisesProvider).value ?? const [];

    // Default: the most trained exercise (first of the list).
    final selected = trained.isEmpty
        ? null
        : trained.firstWhere(
            (e) => e.id == _selectedId,
            orElse: () => trained.first,
          );

    return Card.filled(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CardTitle(l10n.exerciseProgressTitle),
            const SizedBox(height: 8),
            if (selected == null)
              Text(l10n.exerciseProgressEmpty)
            else ...[
              DropdownButtonFormField<String>(
                key: ValueKey(selected.id),
                initialValue: selected.id,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.exerciseLabel),
                items: [
                  for (final e in trained)
                    DropdownMenuItem(
                      value: e.id,
                      child: Text(
                        '${e.name} · ${l10n.sessionsCount(e.sessionCount)}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (id) => setState(() => _selectedId = id),
              ),
              const SizedBox(height: 12),
              _ExerciseChart(exercise: selected),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExerciseChart extends ConsumerWidget {
  const _ExerciseChart({required this.exercise});

  final TrainedExercise exercise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final progress = ref
        .watch(exerciseProgressProvider((exercise.id, exercise.tracking)))
        .value;
    final best = progress?.best;
    if (progress == null || best == null) return const SizedBox(height: 180);

    // Weights are stored in kg; show them in the user's unit.
    final unit = ref.watch(weightUnitProvider);
    final unitLabel = unit.label(l10n);
    final metric = progress.metric;
    final points = metric == ProgressMetric.weight
        ? [
            for (final p in progress.points)
              ProgressPoint(p.date, unit.fromKg(p.value)),
          ]
        : progress.points;

    // Number on the chart axis, and the same number with its unit.
    String axis(double v) => switch (metric) {
      ProgressMetric.duration => formatRest(v.round()),
      _ => formatWeight(v),
    };
    String withUnit(String v) => switch (metric) {
      ProgressMetric.weight => l10n.weightWithUnit(v, unitLabel),
      ProgressMetric.reps => l10n.repsValue(v),
      ProgressMetric.duration => v,
      ProgressMetric.distance => l10n.kmValue(v),
    };
    String signedChange() {
      final change = changeOf(points);
      if (metric != ProgressMetric.duration) return _signed(change);
      final sign = change > 0 ? '+' : (change < 0 ? '−' : '');
      return '$sign${formatRest(change.abs().round())}';
    }

    final headline = switch (metric) {
      ProgressMetric.weight => l10n.personalRecord(
        formatWeight(unit.fromKg(best.weightKg)),
        unitLabel,
        best.reps,
      ),
      ProgressMetric.reps => l10n.bestReps(best.reps),
      ProgressMetric.duration => l10n.bestDuration(
        formatRest(best.durationSeconds ?? 0),
      ),
      ProgressMetric.distance => l10n.bestDistance(
        formatWeight(best.distanceKm ?? 0),
      ),
    };
    final caption = switch (metric) {
      ProgressMetric.weight => l10n.chartHeaviestSet,
      ProgressMetric.reps => l10n.chartMostReps,
      ProgressMetric.duration => l10n.chartDuration,
      ProgressMetric.distance => l10n.chartDistance,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(headline, style: theme.textTheme.titleMedium),
        if (points.length > 1)
          Text(
            l10n.changeSince(
              withUnit(signedChange()),
              MaterialLocalizations.of(context)
                  .formatShortMonthDay(points.first.date.toLocal()),
            ),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        const SizedBox(height: 4),
        Text(
          caption,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        ProgressChart(
          points: points,
          formatValue: axis,
          semanticLabel: _semantics(context, points, (v) => withUnit(axis(v))),
        ),
      ],
    );
  }
}
