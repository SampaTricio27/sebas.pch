import 'package:material_ui/material_ui.dart';

import '../../../../core/database/enums.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/nutrition_calculator.dart';

/// Big daily calories plus the three macros.
class PlanCard extends StatelessWidget {
  const PlanCard({super.key, required this.plan, required this.goal});

  final NutritionPlan plan;
  final FitnessGoal goal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final change = (plan.weeklyChangeKg * 10).round() / 10;
    final changeText = change == 0
        ? '0'
        : '${change > 0 ? '+' : '−'}${formatWeight(change.abs())}';

    return Card.filled(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              goal.label(l10n),
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            Text(
              l10n.caloriesPerDay(formatThousands(plan.targetCalories)),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(l10n.maintenanceCalories(formatThousands(plan.tdee))),
            Text(l10n.weeklyChange(changeText)),
            const SizedBox(height: 16),
            Row(
              children: [
                _Macro(label: l10n.protein, grams: plan.proteinG),
                _Macro(label: l10n.carbs, grams: plan.carbsG),
                _Macro(label: l10n.fat, grams: plan.fatG),
              ],
            ),
            if (plan.adjustedForMinor || plan.raisedToMinimum) ...[
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: theme.colorScheme.tertiary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      plan.adjustedForMinor ? l10n.minorNote : l10n.minimumNote,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Macro extends StatelessWidget {
  const _Macro({required this.label, required this.grams});

  final String label;
  final int grams;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            l10n.gramsValue(grams),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
