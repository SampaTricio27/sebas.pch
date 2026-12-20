import 'package:material_ui/material_ui.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/enums.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/utils/duration_format.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../core/utils/weight_units.dart';
import '../../../../l10n/app_localizations.dart';

/// Three aligned columns: set number, weight and reps.
class SetRowLayout extends StatelessWidget {
  const SetRowLayout({
    super.key,
    required this.number,
    required this.weight,
    required this.reps,
    this.style,
  });

  final Widget number;
  final Widget weight;
  final Widget reps;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle.merge(
      style: style,
      textAlign: TextAlign.center,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Expanded(child: number),
            Expanded(child: weight),
            Expanded(child: reps),
          ],
        ),
      ),
    );
  }
}

/// Titles of the 2nd and 3rd columns, by how the exercise is recorded.
(String, String) setColumnTitles(
  AppLocalizations l10n,
  ExerciseTracking tracking,
  WeightUnit unit,
) => switch (tracking) {
  ExerciseTracking.weightReps => (unit.label(l10n), l10n.repsColumn),
  ExerciseTracking.time => (l10n.timeColumn, ''),
  ExerciseTracking.cardio => (l10n.timeColumn, l10n.distanceColumn),
};

/// Values of the 2nd and 3rd columns for one set.
(String, String) setCells(
  ExerciseSet set,
  ExerciseTracking tracking,
  WeightUnit unit,
) {
  final time = formatElapsed(Duration(seconds: set.durationSeconds ?? 0));
  return switch (tracking) {
    ExerciseTracking.weightReps => (
      formatWeight(unit.fromKg(set.weightKg)),
      '${set.reps}',
    ),
    ExerciseTracking.time => (time, ''),
    ExerciseTracking.cardio => (
      time,
      set.distanceKm == null ? '—' : formatWeight(set.distanceKm!),
    ),
  };
}
