import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/duration_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/routine_models.dart';

/// One routine day: its exercises with sets × reps and rest.
class RoutineDayCard extends StatelessWidget {
  const RoutineDayCard({
    super.key,
    required this.day,
    required this.onStart,
    this.onRemove,
    this.highlighted = false,
  });

  final RoutineDayDetail day;
  final VoidCallback onStart;

  /// "Quitar este día" in the card's menu (null = no menu).
  final VoidCallback? onRemove;

  /// The next day to train gets a different color.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card.filled(
      margin: const EdgeInsets.only(bottom: 12),
      // The next day stands out with a dark-blue border.
      shape: highlighted
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: scheme.primary, width: 2),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (highlighted)
              Text(
                l10n.nextDayTitle,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: Text(day.day.name, style: theme.textTheme.titleLarge),
                ),
                if (onRemove case final remove?)
                  PopupMenuButton<bool>(
                    onSelected: (_) => remove(),
                    itemBuilder: (_) => [
                      PopupMenuItem(value: true, child: Text(l10n.removeDay)),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 8),
            for (final e in day.exercises)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.exercise.name, style: theme.textTheme.bodyLarge),
                    Text(
                      '${e.entry.repsMax == 0 ? l10n.setsOnly(e.entry.sets) : l10n.setsTimesReps(e.entry.sets, e.entry.repsMin, e.entry.repsMax)}'
                      ' · ${l10n.restTime(formatRest(e.entry.restSeconds))}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            Align(
              alignment: Alignment.centerRight,
              child: highlighted
                  ? FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      icon: const Icon(Icons.play_arrow),
                      label: Text(l10n.startDay),
                      onPressed: onStart,
                    )
                  : TextButton.icon(
                      icon: const Icon(Icons.play_arrow),
                      label: Text(l10n.startThisDay),
                      onPressed: onStart,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
