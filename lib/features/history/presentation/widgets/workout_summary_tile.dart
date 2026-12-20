import 'package:material_ui/material_ui.dart';

import '../../../../core/database/enums.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/utils/duration_format.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../core/utils/weight_units.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workouts/data/workout_models.dart';

/// One row of the history list.
class WorkoutSummaryTile extends StatelessWidget {
  const WorkoutSummaryTile({
    super.key,
    required this.summary,
    this.unit = WeightUnit.kg,
    this.onTap,
  });

  final WorkoutSummary summary;

  /// Unit for the volume.
  final WeightUnit unit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);

    final details = [
      material.formatMediumDate(summary.startedAt.toLocal()),
      formatDurationShort(summary.duration),
      if (summary.exerciseCount > 0) l10n.exercisesCount(summary.exerciseCount),
      if (summary.volumeKg > 0)
        l10n.volumeValue(
          formatThousands(unit.fromKg(summary.volumeKg)),
          unit.label(l10n),
        ),
    ];

    return ListTile(
      leading: const Icon(Icons.fitness_center),
      title: Text(summary.name ?? l10n.workoutDefaultName),
      subtitle: Text(details.join(' · ')),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
