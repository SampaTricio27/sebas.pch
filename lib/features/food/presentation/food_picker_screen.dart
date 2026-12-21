import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/biggie.dart';

import '../../../core/database/enums.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/utils/number_format.dart';
import '../../../core/utils/text_search.dart';
import '../../../l10n/app_localizations.dart';
import '../../history/domain/training_stats.dart';
import '../data/food_repository.dart';
import '../domain/food_diary.dart';
import '../domain/food_item.dart';
import 'custom_food_screen.dart';
import 'food_providers.dart';
import 'widgets/food_amount_sheet.dart';

/// Search the catalog (and the user's own foods) and log one on [day].
/// Pops with the logged food's name, or null if nothing was logged.
class FoodPickerScreen extends ConsumerStatefulWidget {
  const FoodPickerScreen({super.key, required this.day});

  /// Local day of the diary the food goes to.
  final DateTime day;

  @override
  ConsumerState<FoodPickerScreen> createState() => _FoodPickerScreenState();
}

class _FoodPickerScreenState extends ConsumerState<FoodPickerScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final foods = ref.watch(allFoodsProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          decoration: InputDecoration(
            hintText: l10n.searchFood,
            border: InputBorder.none,
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
      ),
      body: switch (foods) {
        AsyncData(:final value) => _buildList(context, value),
        AsyncError() => Center(
          child: BiggieMessage(
            mood: BiggieMood.outOfBreath,
            text: l10n.genericError,
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _buildList(BuildContext context, List<FoodItem> all) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final filtered = all.where((f) => matchesSearch(f.name, _query)).toList();

    // The user's foods ("other") first, then the catalog order.
    const order = [FoodCategory.other, ...FoodCategory.values];
    final groups = <FoodCategory, List<FoodItem>>{
      for (final category in order)
        category: [
          for (final f in filtered)
            if (f.category == category) f,
        ],
    }..removeWhere((_, list) => list.isEmpty);

    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            l10n.approxValuesNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.add),
          title: Text(
            _query.trim().isEmpty
                ? l10n.createFood
                : l10n.createFoodNamed(_query.trim()),
          ),
          onTap: () => _createFood(context),
        ),
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.noFoodFound, textAlign: TextAlign.center),
          ),
        for (final MapEntry(key: category, value: list) in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              category.label(l10n),
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          for (final food in list)
            ListTile(
              title: Text(food.name),
              subtitle: Text(food.servingName),
              trailing: Text(
                l10n.kcalValue(formatThousands(food.perServing.kcal)),
              ),
              onTap: () => _log(context, food),
            ),
        ],
      ],
    );
  }

  Future<void> _createFood(BuildContext context) async {
    final created = await Navigator.of(context).push<FoodItem>(
      MaterialPageRoute(
        builder: (_) => CustomFoodScreen(initialName: _query.trim()),
      ),
    );
    if (created != null && context.mounted) await _log(context, created);
  }

  Future<void> _log(BuildContext context, FoodItem food) async {
    final now = DateTime.now();
    final result = await showFoodAmountSheet(
      context,
      foodName: food.name,
      servingName: food.servingName,
      servingGrams: food.servingGrams,
      perServing: food.perServing,
      meal: mealForTime(now),
    );
    if (result is! SaveFoodAmount) return;

    // Today: the real time. Another day: noon, so it stays inside that day.
    final isToday = dateOnly(now) == dateOnly(widget.day);
    final day = widget.day;
    await ref
        .read(foodRepositoryProvider)
        .logFood(
          food,
          servings: result.servings,
          meal: result.meal,
          eatenAt: isToday ? null : DateTime(day.year, day.month, day.day, 12),
        );
    if (context.mounted) Navigator.of(context).pop(food.name);
  }
}
