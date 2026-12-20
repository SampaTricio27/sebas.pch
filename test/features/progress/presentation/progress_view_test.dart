import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/app_database.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/features/history/presentation/history_screen.dart';
import 'package:gym_app/features/progress/domain/progress.dart';
import 'package:gym_app/features/progress/presentation/widgets/progress_chart.dart';
import 'package:gym_app/features/workouts/data/workout_models.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_profile_repository.dart';
import '../../../helpers/fake_workout_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  DateTime day(int d) => DateTime.utc(2026, 12, d, 18);

  BodyWeightEntry weight(int d, double kg) => BodyWeightEntry(
    id: 'b$d',
    createdAt: day(d),
    updatedAt: day(d),
    measuredAt: day(d),
    weightKg: kg,
  );

  SetRecord set(String w, int d, double kg, int reps) =>
      SetRecord(workoutId: w, startedAt: day(d), weightKg: kg, reps: reps);

  Future<void> pumpProgress(
    WidgetTester tester, {
    FakeWorkoutRepository? workouts,
    FakeProfileRepository? profile,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await pumpScreen(
      tester,
      HistoryScreen(clock: () => DateTime(2026, 12, 14)),
      workouts: workouts ?? FakeWorkoutRepository(),
      profile: profile,
    );
    await tester.tap(find.text('Progreso'));
    await settle(tester);
    // Riverpod pauses providers of hidden widgets during the tab animation;
    // one more pump lets them resume and deliver their data.
    await settle(tester);
  }

  testWidgets('without data it explains how to get charts', (tester) async {
    await pumpProgress(tester);
    expect(find.textContaining('Registra tu peso'), findsOneWidget);
    expect(find.textContaining('Termina un entrenamiento'), findsOneWidget);
    expect(find.byType(ProgressChart), findsNothing);
  });

  testWidgets('body weight and exercise charts', (tester) async {
    await pumpProgress(
      tester,
      profile: FakeProfileRepository.withProfile(
        weightHistory: [weight(1, 80), weight(8, 78.5), weight(14, 77.6)],
      ),
      workouts: FakeWorkoutRepository(
        trainedExercises: const [
          TrainedExercise(id: 'squat', name: 'Sentadilla', sessionCount: 3),
          TrainedExercise(id: 'bench', name: 'Press de banca', sessionCount: 1),
        ],
        exerciseSets: {
          'squat': [
            set('w1', 2, 80, 5),
            set('w2', 5, 82.5, 5),
            set('w3', 9, 85, 5),
            set('w3', 9, 80, 8),
          ],
          'bench': [set('w1', 2, 60, 8)],
        },
      ),
    );

    expect(find.text('77,6 kg'), findsOneWidget);
    expect(find.textContaining('−2,4 kg desde'), findsOneWidget);
    expect(find.text('Mejor serie: 85 kg × 5'), findsOneWidget);
    expect(find.textContaining('+5 kg desde'), findsOneWidget);
    expect(find.byType(ProgressChart), findsNWidgets(2));

    await tester.tap(find.text('Sentadilla · 3 sesiones'));
    await settle(tester);
    await tester.tap(find.text('Press de banca · 1 sesión').last);
    await settle(tester);
    expect(find.text('Mejor serie: 60 kg × 8'), findsOneWidget);
    expect(find.textContaining('+5 kg desde'), findsNothing);
  });

  testWidgets('bodyweight exercises show reps', (tester) async {
    await pumpProgress(
      tester,
      workouts: FakeWorkoutRepository(
        trainedExercises: const [
          TrainedExercise(id: 'pull', name: 'Dominadas', sessionCount: 2),
        ],
        exerciseSets: {
          'pull': [set('w1', 2, 0, 6), set('w2', 6, 0, 8)],
        },
      ),
    );
    expect(find.text('Mejor serie: 8 repeticiones'), findsOneWidget);
    expect(find.textContaining('+2 reps desde'), findsOneWidget);
    expect(find.text('Más repeticiones de cada entrenamiento'), findsOneWidget);
  });

  testWidgets('cardio shows distance in km', (tester) async {
    SetRecord run(String w, int d, int min, double km) => SetRecord(
      workoutId: w,
      startedAt: day(d),
      weightKg: 0,
      reps: 0,
      durationSeconds: min * 60,
      distanceKm: km,
    );
    await pumpProgress(
      tester,
      workouts: FakeWorkoutRepository(
        trainedExercises: const [
          TrainedExercise(
            id: 'treadmill',
            name: 'Caminadora',
            sessionCount: 2,
            tracking: ExerciseTracking.cardio,
          ),
        ],
        exerciseSets: {
          'treadmill': [run('w1', 2, 20, 2.5), run('w2', 6, 25, 3.1)],
        },
      ),
    );
    expect(find.text('Mayor distancia: 3,1 km'), findsOneWidget);
    expect(find.textContaining('+0,6 km desde'), findsOneWidget);
    expect(find.text('Distancia de cada entrenamiento (km)'), findsOneWidget);
  });
}
