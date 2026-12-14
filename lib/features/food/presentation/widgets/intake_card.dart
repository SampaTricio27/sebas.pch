import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/number_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../nutrition/domain/nutrition_calculator.dart';
import '../../domain/food_diary.dart';
import '../../domain/nutrients.dart';

/// What was eaten in the day compared with the plan. Without a plan it only
/// shows the totals.
class IntakeCard extends StatelessWidget {
  const IntakeCard({super.key, required this.total, required this.plan});

  final Nutrients total;
  final NutritionPlan? plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final plan = this.plan;

    return Card.filled(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: plan == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.eatenToday(formatThousands(total.kcal)),
                    style: theme.textTheme.titleLarge,
                  ),
                  Text(
                    l10n.macrosShort(
                      total.proteinG.round(),
                      total.carbsG.round(),
                      total.fatG.round(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.noPlanForTargets,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              )
            : _withPlan(context, plan),
      ),
    );
  }

  Widget _withPlan(BuildContext context, NutritionPlan plan) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final left = plan.targetCalories - total.kcal.round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.kcalOfTarget(
            formatThousands(total.kcal),
            formatThousands(plan.targetCalories),
          ),
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        _Bar(value: progressOf(total.kcal, plan.targetCalories.toDouble())),
        const SizedBox(height: 4),
        Text(
          left >= 0
              ? l10n.kcalLeft(formatThousands(left))
              : l10n.kcalOver(formatThousands(-left)),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: left >= 0
                ? theme.colorScheme.onSurfaceVariant
                : theme.colorScheme.error,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _MacroProgress(
              label: l10n.protein,
              eaten: total.proteinG,
              target: plan.proteinG,
            ),
            const SizedBox(width: 12),
            _MacroProgress(
              label: l10n.carbs,
              eaten: total.carbsG,
              target: plan.carbsG,
            ),
            const SizedBox(width: 12),
            _MacroProgress(
              label: l10n.fat,
              eaten: total.fatG,
              target: plan.fatG,
            ),
          ],
        ),
      ],
    );
  }
}

class _MacroProgress extends StatelessWidget {
  const _MacroProgress({
    required this.label,
    required this.eaten,
    required this.target,
  });

  final String label;
  final double eaten;
  final int target;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium),
          const SizedBox(height: 4),
          _Bar(value: progressOf(eaten, target.toDouble())),
          const SizedBox(height: 4),
          Text(
            l10n.gramsOfTarget(eaten.round(), target),
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(value: value, minHeight: 8),
    );
  }
}
