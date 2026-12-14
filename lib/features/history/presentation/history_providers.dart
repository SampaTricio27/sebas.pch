import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../workouts/data/workout_models.dart';
import '../../workouts/data/workout_repository.dart';

/// Finished workouts, newest first. Updates by itself.
final historyProvider = StreamProvider<List<WorkoutSummary>>(
  (ref) => ref.watch(workoutRepositoryProvider).watchHistory(),
);

/// One workout by id (for the detail screen). `family` = one provider
/// per id, created on demand.
final workoutDetailProvider = StreamProvider.family<WorkoutDetail?, String>(
  (ref, id) => ref.watch(workoutRepositoryProvider).watchWorkout(id),
);
