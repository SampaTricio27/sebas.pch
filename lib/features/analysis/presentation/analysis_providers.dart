import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../history/presentation/history_providers.dart';
import '../../progress/domain/progress.dart';
import '../../workouts/data/workout_repository.dart';
import '../domain/workout_analysis.dart';

/// Sets of earlier workouts, per exercise, to compare a workout with.
final previousSetsProvider =
    StreamProvider.family<Map<String, List<SetRecord>>, String>(
      (ref, workoutId) =>
          ref.watch(workoutRepositoryProvider).watchPreviousSets(workoutId),
    );

/// "Cómo te fue" for a finished workout (null while loading or in progress).
final workoutAnalysisProvider = Provider.family<WorkoutAnalysis?, String>((
  ref,
  workoutId,
) {
  final detail = ref.watch(workoutDetailProvider(workoutId)).value;
  final previous = ref.watch(previousSetsProvider(workoutId)).value;
  if (detail == null || previous == null || detail.isInProgress) return null;
  return analyzeWorkout(detail, previous);
});
