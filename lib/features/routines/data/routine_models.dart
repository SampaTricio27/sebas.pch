import '../../../core/database/app_database.dart';

/// A routine ready to be saved (built from the generator's output).
class RoutineDraft {
  const RoutineDraft({required this.name, required this.days});

  final String name;
  final List<RoutineDayDraft> days;
}

class RoutineDayDraft {
  const RoutineDayDraft({required this.name, required this.exercises});

  final String name;
  final List<RoutineExerciseDraft> exercises;
}

class RoutineExerciseDraft {
  const RoutineExerciseDraft({
    required this.exerciseId,
    required this.sets,
    required this.repsMin,
    required this.repsMax,
    required this.restSeconds,
  });

  final String exerciseId;
  final int sets;
  final int repsMin;
  final int repsMax;
  final int restSeconds;
}

/// The active routine with its days and exercises, ready for the screen.
class RoutineDetail {
  const RoutineDetail({required this.routine, required this.days});

  final Routine routine;
  final List<RoutineDayDetail> days;
}

class RoutineDayDetail {
  const RoutineDayDetail({required this.day, required this.exercises});

  final RoutineDay day;
  final List<RoutineExerciseDetail> exercises;
}

class RoutineExerciseDetail {
  const RoutineExerciseDetail({required this.entry, required this.exercise});

  final RoutineDayExercise entry;
  final Exercise exercise;
}

/// A saved routine for the "Mis rutinas" list.
class RoutineSummary {
  const RoutineSummary({required this.routine, required this.dayCount});

  final Routine routine;
  final int dayCount;
}
