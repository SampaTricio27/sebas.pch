import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/app_database.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/features/history/presentation/workout_detail_screen.dart';
import 'package:gym_app/features/progress/domain/progress.dart';
import 'package:gym_app/features/workouts/data/workout_models.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_settings_repository.dart';
import '../../../helpers/fake_workout_repository.dart';
import '../../../helpers/pump_app.dart';

final _start = DateTime.utc(2026, 12, 18, 15);
final _before = DateTime.utc(2026, 12, 15, 15);

WorkoutExerciseDetail _exercise(
  String exerciseId,
  int order,
  List<(double, int)> sets,
) {
  final entryId = 'e$order';
  return WorkoutExerciseDetail(
    entry: WorkoutExercise(
      id: entryId,
      createdAt: _start,
      updatedAt: _start,
      workoutId: 'w',
      exerciseId: exerciseId,
      orderIndex: order,
    ),
    exercise: fakeCatalog.firstWhere((e) => e.id == exerciseId),
    sets: [
      for (final (i, (kg, reps)) in sets.indexed)
        ExerciseSet(
          id: '$entryId-s$i',
          createdAt: _start,
          updatedAt: _start,
          workoutExerciseId: entryId,
          setNumber: i + 1,
          reps: reps,
          weightKg: kg,
          isWarmup: false,
        ),
    ],
  );
}

SetRecord _old(double kg, int reps) =>
    SetRecord(workoutId: 'old', startedAt: _before, weightKg: kg, reps: reps);

Future<void> _pump(WidgetTester tester, {WeightUnit unit = WeightUnit.kg}) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);

  final detail = WorkoutDetail(
    workout: Workout(
      id: 'w',
      createdAt: _start,
      updatedAt: _start,
      startedAt: _start,
      endedAt: _start.add(const Duration(hours: 1)),
    ),
    exercises: [
      _exercise('bench', 0, [(60, 12), (60, 12), (60, 12)]),
      _exercise('squat', 1, [(60, 8)]),
      _exercise('row', 2, [(40, 10)]),
    ],
  );
  return pumpScreen(
    tester,
    const WorkoutDetailScreen(workoutId: 'w'),
    workouts: FakeWorkoutRepository(
      details: {'w': detail},
      previousSets: {
        'w': {
          'bench': [_old(60, 10)],
          'squat': [_old(65, 6)],
        },
      },
    ),
    settings: FakeSettingsRepository(weightUnit: unit),
  );
}

void main() {
  testWidgets('shows records, comparison and next step', (tester) async {
    await _pump(tester);

    expect(find.text('Cómo te fue'), findsOneWidget);
    expect(
      find.text('Mejoraste en 1 de 2 ejercicios · 1 récord nuevo'),
      findsOneWidget,
    );
    expect(find.text('¡Nuevo récord! 60 kg × 12'), findsOneWidget);
    expect(
      find.text(
        'Hiciste 12 reps en todas las series: '
        'la próxima vez prueba con 62,5 kg',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('Menos que la vez pasada (65 kg × 6)'),
      findsOneWidget,
    );
    expect(
      find.text('Primera vez: esta es tu marca a superar'),
      findsOneWidget,
    );
  });

  testWidgets('in pounds, suggests the next plate in lb', (tester) async {
    await _pump(tester, unit: WeightUnit.lb);
    // 60 kg ≈ 132 lb → rounded to 130 lb, plus 5 lb.
    expect(
      find.textContaining('la próxima vez prueba con 135 lb'),
      findsOneWidget,
    );
  });
}
