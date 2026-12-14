import '../../../core/database/enums.dart';
import '../../../core/database/seed/default_exercises.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../l10n/app_localizations.dart';
import '../data/routine_models.dart';
import '../domain/routine_generator.dart';

/// A ready-made routine ("Rutinas prediseñadas"): just generator settings.
class RoutinePreset {
  const RoutinePreset(this.request, this.title, this.description);

  final RoutineRequest request;
  final String Function(AppLocalizations) title;
  final String Function(AppLocalizations) description;
}

final routinePresets = [
  RoutinePreset(
    const RoutineRequest(
      goal: FitnessGoal.recomp,
      experience: ExperienceLevel.beginner,
      daysPerWeek: 3,
      location: TrainingLocation.gym,
    ),
    (l10n) => l10n.presetBeginner,
    (l10n) => l10n.presetBeginnerDescription,
  ),
  RoutinePreset(
    const RoutineRequest(
      goal: FitnessGoal.bulk,
      experience: ExperienceLevel.intermediate,
      daysPerWeek: 4,
      location: TrainingLocation.gym,
    ),
    (l10n) => l10n.presetHypertrophy,
    (l10n) => l10n.presetHypertrophyDescription,
  ),
  RoutinePreset(
    const RoutineRequest(
      goal: FitnessGoal.recomp,
      experience: ExperienceLevel.beginner,
      daysPerWeek: 3,
      location: TrainingLocation.home,
    ),
    (l10n) => l10n.presetHome,
    (l10n) => l10n.presetHomeDescription,
  ),
];

/// Name for a routine made from the user's profile: "Recomposición · 3 días".
String profileRoutineName(
  RoutineRequest request,
  int days,
  AppLocalizations l10n,
) => '${request.goal.label(l10n)} · ${l10n.daysCount(days)}';

/// Turns the generator's output into something the repository can save:
/// Spanish day names and real exercise ids.
RoutineDraft buildRoutineDraft(
  PlannedRoutine planned, {
  required String name,
  required AppLocalizations l10n,
}) {
  // Add "A/B/C" only when a kind of day appears more than once.
  final kindCount = <DayKind, int>{};
  for (final day in planned.days) {
    kindCount[day.kind] = (kindCount[day.kind] ?? 0) + 1;
  }
  const letters = ['A', 'B', 'C'];

  return RoutineDraft(
    name: name,
    days: [
      for (final day in planned.days)
        RoutineDayDraft(
          name: kindCount[day.kind]! > 1
              ? '${day.kind.label(l10n)} ${letters[day.variant]}'
              : day.kind.label(l10n),
          exercises: [
            for (final e in day.exercises)
              RoutineExerciseDraft(
                exerciseId: defaultExerciseId(e.exerciseKey),
                sets: e.sets,
                repsMin: e.repsMin,
                repsMax: e.repsMax,
                restSeconds: e.restSeconds,
              ),
          ],
        ),
    ],
  );
}
