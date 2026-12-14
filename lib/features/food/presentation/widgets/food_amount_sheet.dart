import 'package:material_ui/material_ui.dart';

import '../../../../core/database/enums.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/nutrients.dart';

/// What the user decided in the sheet.
sealed class FoodAmountResult {
  const FoodAmountResult();
}

class SaveFoodAmount extends FoodAmountResult {
  const SaveFoodAmount({required this.servings, required this.meal});

  final double servings;
  final Meal meal;
}

class DeleteFoodEntry extends FoodAmountResult {
  const DeleteFoodEntry();
}

/// Bottom sheet to choose how many servings and for which meal.
/// [canDelete] shows "Borrar" (when editing a diary entry).
Future<FoodAmountResult?> showFoodAmountSheet(
  BuildContext context, {
  required String foodName,
  required String servingName,
  required Nutrients perServing,
  double? servingGrams,
  double servings = 1,
  required Meal meal,
  bool canDelete = false,
}) {
  return showModalBottomSheet<FoodAmountResult>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _FoodAmountSheet(
      foodName: foodName,
      servingName: servingName,
      perServing: perServing,
      servingGrams: servingGrams,
      servings: servings,
      meal: meal,
      canDelete: canDelete,
    ),
  );
}

class _FoodAmountSheet extends StatefulWidget {
  const _FoodAmountSheet({
    required this.foodName,
    required this.servingName,
    required this.perServing,
    required this.servingGrams,
    required this.servings,
    required this.meal,
    required this.canDelete,
  });

  final String foodName;
  final String servingName;
  final Nutrients perServing;
  final double? servingGrams;
  final double servings;
  final Meal meal;
  final bool canDelete;

  @override
  State<_FoodAmountSheet> createState() => _FoodAmountSheetState();
}

class _FoodAmountSheetState extends State<_FoodAmountSheet> {
  static const _step = 0.5;
  static const _max = 20.0;

  late double _servings = widget.servings;
  late Meal _meal = widget.meal;

  void _change(double delta) {
    setState(() {
      _servings = (_servings + delta).clamp(_step, _max).toDouble();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final total = widget.perServing * _servings;
    final grams = widget.servingGrams;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.foodName, style: theme.textTheme.titleLarge),
            Text(
              grams == null
                  ? widget.servingName
                  : '${widget.servingName} · '
                        '${l10n.approxGrams(formatWeight(grams.roundToDouble()))}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.servingsLabel, style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Row(
              children: [
                IconButton.filledTonal(
                  iconSize: 28,
                  onPressed: _servings > _step ? () => _change(-_step) : null,
                  icon: const Icon(Icons.remove),
                ),
                Expanded(
                  child: Text(
                    formatWeight(_servings),
                    key: const Key('servings'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                ),
                IconButton.filledTonal(
                  iconSize: 28,
                  onPressed: _servings < _max ? () => _change(_step) : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              l10n.kcalValue(formatThousands(total.kcal)),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            Text(
              l10n.macrosShort(
                total.proteinG.round(),
                total.carbsG.round(),
                total.fatG.round(),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(l10n.mealLabel, style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final meal in Meal.values)
                  ChoiceChip(
                    label: Text(meal.label(l10n)),
                    selected: meal == _meal,
                    onSelected: (_) => setState(() => _meal = meal),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context)
                      .pop(SaveFoodAmount(servings: _servings, meal: _meal)),
              child: Text(l10n.save),
            ),
            if (widget.canDelete) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.delete),
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                onPressed: () =>
                    Navigator.of(context).pop(const DeleteFoodEntry()),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
