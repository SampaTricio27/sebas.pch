import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/core/theme/app_theme.dart';
import 'package:gym_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gym_app/features/exercises/data/exercise_repository.dart';
import 'package:gym_app/features/food/data/food_repository.dart';
import 'package:gym_app/features/nutrition/data/profile_repository.dart';
import 'package:gym_app/features/routines/data/routine_repository.dart';
import 'package:gym_app/features/settings/data/settings_repository.dart';
import 'package:gym_app/features/workouts/data/workout_repository.dart';

import 'fake_food_repository.dart';
import 'fake_profile_repository.dart';
import 'fake_routine_repository.dart';
import 'fake_settings_repository.dart';
import 'fake_workout_repository.dart';

/// Starts the whole app with in-memory fake repositories.
/// By default the user already has a profile (no welcome questionnaire).
Future<void> pumpApp(
  WidgetTester tester, {
  required FakeWorkoutRepository workouts,
  FakeProfileRepository? profile,
  FakeRoutineRepository? routines,
  FakeFoodRepository? food,
  FakeSettingsRepository? settings,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        workoutRepositoryProvider.overrideWithValue(workouts),
        exerciseRepositoryProvider.overrideWithValue(FakeExerciseRepository()),
        profileRepositoryProvider.overrideWithValue(
          profile ?? FakeProfileRepository.withProfile(),
        ),
        routineRepositoryProvider.overrideWithValue(
          routines ?? FakeRoutineRepository(),
        ),
        foodRepositoryProvider.overrideWithValue(food ?? FakeFoodRepository()),
        settingsRepositoryProvider.overrideWithValue(
          settings ?? FakeSettingsRepository(),
        ),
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

/// Shows a single screen with the app's theme and Spanish texts.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  required FakeWorkoutRepository workouts,
  FakeProfileRepository? profile,
  FakeRoutineRepository? routines,
  FakeFoodRepository? food,
  FakeSettingsRepository? settings,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        workoutRepositoryProvider.overrideWithValue(workouts),
        exerciseRepositoryProvider.overrideWithValue(FakeExerciseRepository()),
        profileRepositoryProvider.overrideWithValue(
          profile ?? FakeProfileRepository.withProfile(),
        ),
        routineRepositoryProvider.overrideWithValue(
          routines ?? FakeRoutineRepository(),
        ),
        foodRepositoryProvider.overrideWithValue(food ?? FakeFoodRepository()),
        settingsRepositoryProvider.overrideWithValue(
          settings ?? FakeSettingsRepository(),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    ),
  );
  await settle(tester);
}
