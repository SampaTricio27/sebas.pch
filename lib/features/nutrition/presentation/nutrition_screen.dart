import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/biggie.dart';

import '../../../core/theme/app_theme.dart';

import '../../../core/utils/number_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../food/presentation/food_diary_view.dart';
import '../data/profile_repository.dart';
import 'nutrition_providers.dart';
import 'profile_questionnaire_screen.dart';
import 'widgets/nutrition_tips.dart';
import 'widgets/plan_card.dart';
import 'widgets/weight_dialog.dart';

/// Two tabs: «Hoy» (food diary, opened first because it is used every day)
/// and «Mi plan» (calories, macros, weight and tips).
class NutritionScreen extends ConsumerWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider);
    final snapshot = profile.value;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.navNutrition),
          actions: [
            if (snapshot != null)
              IconButton(
                tooltip: l10n.edit,
                icon: const Icon(Icons.edit),
                onPressed: () => _openQuestionnaire(context, snapshot),
              ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.nutritionTabToday),
              Tab(text: l10n.nutritionTabPlan),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            const FoodDiaryView(),
            switch (profile) {
              AsyncData(value: null) => _CreatePlan(
                onPressed: () => _openQuestionnaire(context, null),
              ),
              AsyncData(:final value?) => _buildPlan(context, ref, value),
              AsyncError() => Center(
                child: BiggieMessage(
                  mood: BiggieMood.outOfBreath,
                  text: l10n.genericError,
                ),
              ),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ],
        ),
      ),
    );
  }

  Widget _buildPlan(
    BuildContext context,
    WidgetRef ref,
    ProfileSnapshot snapshot,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final plan = ref.watch(nutritionPlanProvider).value;
    final weight = snapshot.weightKg;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (plan != null)
          PlanCard(plan: plan, goal: snapshot.profile.goal)
        else
          Text(l10n.missingWeight),
        const SizedBox(height: 12),
        Card.filled(
          margin: EdgeInsets.zero,
          child: ListTile(
            leading: const Icon(Icons.monitor_weight_outlined),
            title: Text(l10n.yourWeight),
            subtitle: Text(weight == null ? '—' : '${formatWeight(weight)} kg'),
            trailing: FilledButton.tonal(
              style: AppTheme.secondaryButton(theme.colorScheme).copyWith(
                minimumSize: const WidgetStatePropertyAll(Size(0, 40)),
              ),
              onPressed: () => _logWeight(context, ref, weight),
              child: Text(l10n.logWeight),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(l10n.tipsTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final tip in nutritionTips(snapshot.profile.goal, l10n))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(tip)),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _logWeight(
    BuildContext context,
    WidgetRef ref,
    double? current,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context).weightLogged;
    final weight = await showWeightDialog(context, initial: current);
    if (weight == null) return;
    await ref.read(profileRepositoryProvider).logWeight(weight);
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  void _openQuestionnaire(BuildContext context, ProfileSnapshot? snapshot) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileQuestionnaireScreen(initial: snapshot),
      ),
    );
  }
}

class _CreatePlan extends StatelessWidget {
  const _CreatePlan({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: Biggie(mood: BiggieMood.ready, size: 120, decorative: true),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.createPlanTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(l10n.createPlanBody, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          FilledButton(onPressed: onPressed, child: Text(l10n.createPlanTitle)),
        ],
      ),
    );
  }
}
