import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/training_stats.dart';

/// A month grid where trained days are filled circles.
/// Hand-made (no calendar package) to keep the app light.
class TrainingCalendar extends StatelessWidget {
  const TrainingCalendar({
    super.key,
    required this.month,
    required this.trainedDays,
    required this.today,
    required this.onMonthChanged,
    required this.onDayTapped,
    this.selectedDay,
  });

  /// Any day of the month to show.
  final DateTime month;

  /// Local days (from [dateOnly]) with at least one workout.
  final Set<DateTime> trainedDays;
  final DateTime today;
  final DateTime? selectedDay;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onDayTapped;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final theme = Theme.of(context);

    // Material says which day starts the week in this language (0 = Sunday).
    final firstIndex = material.firstDayOfWeekIndex;
    final firstWeekday = firstIndex == 0 ? DateTime.sunday : firstIndex;
    final days = monthGridDays(
      month.year,
      month.month,
      firstWeekday: firstWeekday,
    );
    final isCurrentMonth =
        month.year == today.year && month.month == today.month;

    final title = material.formatMonthYear(month);

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: l10n.previousMonth,
              icon: const Icon(Icons.chevron_left),
              onPressed: () =>
                  onMonthChanged(DateTime(month.year, month.month - 1)),
            ),
            Expanded(
              child: Text(
                title[0].toUpperCase() + title.substring(1),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: l10n.nextMonth,
              icon: const Icon(Icons.chevron_right),
              // No future months: there is nothing to see there.
              onPressed: isCurrentMonth
                  ? null
                  : () => onMonthChanged(DateTime(month.year, month.month + 1)),
            ),
          ],
        ),
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Text(
                  material.narrowWeekdays[(firstIndex + i) % 7],
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var week = 0; week < days.length ~/ 7; week++)
          Row(
            children: [
              for (final day in days.skip(week * 7).take(7))
                Expanded(child: _buildDay(context, day)),
            ],
          ),
      ],
    );
  }

  Widget _buildDay(BuildContext context, DateTime day) {
    final scheme = Theme.of(context).colorScheme;
    final inMonth = day.month == month.month;
    final trained = trainedDays.contains(day);
    final isToday = day == dateOnly(today);
    final isSelected = day == selectedDay;

    final Color textColor;
    if (trained) {
      textColor = scheme.onPrimary;
    } else if (inMonth) {
      textColor = scheme.onSurface;
    } else {
      textColor = scheme.onSurface.withValues(alpha: 0.3);
    }

    return AspectRatio(
      aspectRatio: 1,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: inMonth ? () => onDayTapped(day) : null,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: trained
                  ? scheme.primary.withValues(alpha: inMonth ? 1 : 0.4)
                  : null,
              border: isSelected
                  ? Border.all(color: scheme.tertiary, width: 3)
                  : isToday
                  ? Border.all(color: scheme.primary, width: 2)
                  : null,
            ),
            child: Center(
              child: Text(
                '${day.day}',
                style: TextStyle(
                  color: textColor,
                  fontWeight: trained || isToday ? FontWeight.bold : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
