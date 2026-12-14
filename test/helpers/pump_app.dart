import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/features/exercises/data/exercise_repository.dart';
import 'package:gym_app/features/workouts/data/workout_repository.dart';

import 'fake_workout_repository.dart';

/// Starts the whole app with in-memory fake repositories.
Future<void> pumpApp(
  WidgetTester tester, {
  required FakeWorkoutRepository workouts,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        workoutRepositoryProvider.overrideWithValue(workouts),
        exerciseRepositoryProvider.overrideWithValue(FakeExerciseRepository()),
      ],
      child: const GymApp(),
    ),
  );
  await settle(tester);
}

/// Like pumpAndSettle, but with a fixed duration: the stopwatch redraws
/// every second, so the screen never "settles" and pumpAndSettle would
/// wait forever.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}
