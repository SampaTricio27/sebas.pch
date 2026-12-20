import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../workouts/data/workout_repository.dart';
import '../data/routine_models.dart';
import '../data/routine_repository.dart';
import '../domain/next_day.dart';

final activeRoutineProvider = StreamProvider<RoutineDetail?>(
  (ref) => ref.watch(routineRepositoryProvider).watchActiveRoutine(),
);

final lastRoutineDayIdProvider = StreamProvider<String?>(
  (ref) => ref.watch(workoutRepositoryProvider).watchLastRoutineDayId(),
);

/// The routine day to do next, combining two providers.
final nextRoutineDayProvider = Provider<RoutineDayDetail?>((ref) {
  final routine = ref.watch(activeRoutineProvider).value;
  if (routine == null || routine.days.isEmpty) return null;
  final lastDayId = ref.watch(lastRoutineDayIdProvider).value;
  final index = nextDayIndex([
    for (final d in routine.days) d.day.id,
  ], lastDayId);
  return routine.days[index];
});

/// Every saved routine ("Mis rutinas").
final routinesProvider = StreamProvider<List<RoutineSummary>>(
  (ref) => ref.watch(routineRepositoryProvider).watchRoutines(),
);
