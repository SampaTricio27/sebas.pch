import '../../../../core/database/enums.dart';
import '../../../../l10n/app_localizations.dart';

/// Advice for each goal, plus general advice for everybody.
List<String> nutritionTips(FitnessGoal goal, AppLocalizations l10n) => [
  ...switch (goal) {
    FitnessGoal.cut => [l10n.tipCut1, l10n.tipCut2, l10n.tipCut3, l10n.tipCut4],
    FitnessGoal.bulk => [
      l10n.tipBulk1,
      l10n.tipBulk2,
      l10n.tipBulk3,
      l10n.tipBulk4,
    ],
    FitnessGoal.recomp => [
      l10n.tipRecomp1,
      l10n.tipRecomp2,
      l10n.tipRecomp3,
      l10n.tipRecomp4,
    ],
    FitnessGoal.maintain => [l10n.tipMaintain1, l10n.tipMaintain2],
  },
  l10n.tipGeneral1,
  l10n.tipGeneral2,
];
