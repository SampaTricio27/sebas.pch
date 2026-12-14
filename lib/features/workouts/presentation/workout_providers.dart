import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/workout_models.dart';
import '../data/workout_repository.dart';

/// The workout in progress, or null. Updates by itself on every change.
final activeWorkoutProvider = StreamProvider<WorkoutDetail?>(
  (ref) => ref.watch(workoutRepositoryProvider).watchActiveWorkout(),
);
