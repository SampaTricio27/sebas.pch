import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../nutrition/data/profile_repository.dart';
import '../../workouts/data/workout_models.dart';
import '../../workouts/data/workout_repository.dart';
import '../domain/progress.dart';

/// Body weight over time, oldest first.
final weightProgressProvider = StreamProvider<List<ProgressPoint>>(
  (ref) => ref
      .watch(profileRepositoryProvider)
      .watchWeightHistory()
      .map(
        (entries) => [
          for (final e in entries) ProgressPoint(e.measuredAt, e.weightKg),
        ],
      ),
);

/// Exercises done in finished workouts, the most trained first.
final trainedExercisesProvider = StreamProvider<List<TrainedExercise>>(
  (ref) => ref.watch(workoutRepositoryProvider).watchTrainedExercises(),
);

/// Progress of one exercise (one point per workout).
final exerciseProgressProvider =
    StreamProvider.family<ExerciseProgress, String>(
      (ref, exerciseId) => ref
          .watch(workoutRepositoryProvider)
          .watchExerciseSets(exerciseId)
          .map(exerciseProgress),
    );
