import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/biggie.dart';

import '../../../core/database/enums.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/utils/number_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../history/domain/training_stats.dart';
import '../../nutrition/domain/nutrition_calculator.dart';
import '../../nutrition/presentation/nutrition_providers.dart';
import '../data/food_repository.dart';
import '../domain/food_diary.dart';
import 'food_picker_screen.dart';
import 'food_providers.dart';
import 'widgets/food_amount_sheet.dart';
import 'widgets/intake_card.dart';

/// The food diary of one day: totals against the plan and what was eaten,
/// grouped by meal. Arrows move between days.
class FoodDiaryView extends ConsumerStatefulWidget {
  const FoodDiaryView({super.key, this.clock = DateTime.now});

  final DateTime Function() clock;

  @override
  ConsumerState<FoodDiaryView> createState() => _FoodDiaryViewState();
}

class _FoodDiaryViewState extends ConsumerState<FoodDiaryView> {
  late DateTime _day = dateOnly(widget.clock());

  DateTime get _today => dateOnly(widget.clock());

  void _moveDay(int delta) {
    setState(() {
      _day = DateTime(_day.year, _day.month, _day.day + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entries = ref.watch(diaryProvider(_day));
    final plan = ref.watch(nutritionPlanProvider).value;

    return switch (entries) {
      AsyncData(:final value) => _buildDiary(context, value, plan),
      AsyncError() => Center(
        child: BiggieMessage(
          mood: BiggieMood.outOfBreath,
          text: l10n.genericError,
        ),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }

  Widget _buildDiary(
    BuildContext context,
    List<DiaryEntry> entries,
    NutritionPlan? plan,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final intake = DayIntake(entries);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _DaySwitcher(
          title: _dayTitle(context),
          onPrevious: () => _moveDay(-1),
          onNext: _day.isBefore(_today) ? () => _moveDay(1) : null,
        ),
        const SizedBox(height: 8),
        IntakeCard(total: intake.total, plan: plan),
        const SizedBox(height: 12),
        FilledButton.icon(
          icon: const Icon(Icons.add),
          label: Text(l10n.addFood),
          onPressed: () => _addFood(context),
        ),
        const SizedBox(height: 8),
        if (entries.isEmpty) BiggieMessage(text: l10n.diaryEmpty),
        for (final meal in Meal.values)
          if (entries.any((e) => e.meal == meal)) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 16, 0, 4),
              child: Text(
                '${meal.label(l10n)} · '
                '${l10n.kcalValue(formatThousands(intake.byMeal[meal]!.kcal))}',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            for (final entry in entries.where((e) => e.meal == meal))
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(entry.foodName),
                subtitle: Text(
                  l10n.servingsOf(
                    formatWeight(entry.servings),
                    entry.servingName,
                  ),
                ),
                trailing: Text(
                  l10n.kcalValue(formatThousands(entry.nutrients.kcal)),
                ),
                onTap: () => _editEntry(context, entry),
              ),
          ],
      ],
    );
  }

  String _dayTitle(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = _today;
    if (_day == today) return l10n.today;
    if (_day == DateTime(today.year, today.month, today.day - 1)) {
      return l10n.yesterday;
    }
    return MaterialLocalizations.of(context).formatMediumDate(_day);
  }

  Future<void> _addFood(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final name = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => FoodPickerScreen(day: _day)),
    );
    if (name != null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.foodAdded(name))));
    }
  }

  Future<void> _editEntry(BuildContext context, DiaryEntry entry) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(foodRepositoryProvider);
    final result = await showFoodAmountSheet(
      context,
      foodName: entry.foodName,
      servingName: entry.servingName,
      perServing: entry.nutrients * (1 / entry.servings),
      servings: entry.servings,
      meal: entry.meal,
      canDelete: true,
    );
    switch (result) {
      case SaveFoodAmount(:final servings, :final meal):
        await repo.updateEntry(entry.id, servings: servings, meal: meal);
      case DeleteFoodEntry():
        await repo.deleteEntry(entry.id);
        messenger.showSnackBar(SnackBar(content: Text(l10n.foodDeleted)));
      case null:
        break;
    }
  }
}

class _DaySwitcher extends StatelessWidget {
  const _DaySwitcher({
    required this.title,
    required this.onPrevious,
    required this.onNext,
  });

  final String title;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        IconButton(
          tooltip: l10n.previousDay,
          icon: const Icon(Icons.chevron_left),
          onPressed: onPrevious,
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          tooltip: l10n.nextDay,
          icon: const Icon(Icons.chevron_right),
          onPressed: onNext,
        ),
      ],
    );
  }
}
