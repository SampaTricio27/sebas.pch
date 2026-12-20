import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/app_database.dart';
import 'package:gym_app/features/routines/data/routine_models.dart';
import 'package:gym_app/features/history/presentation/workout_detail_screen.dart';
import 'package:gym_app/features/routines/presentation/my_routines_screen.dart';
import 'package:gym_app/features/routines/presentation/routine_screen.dart';
import 'package:gym_app/features/workouts/data/workout_models.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_routine_repository.dart';
import '../../../helpers/fake_workout_repository.dart';
import '../../../helpers/pump_app.dart';

final _start = DateTime.utc(2026, 12, 18, 15);

ExerciseSet _set(String id, String entryId, int n, int reps, double kg) =>
    ExerciseSet(
      id: id,
      createdAt: _start,
      updatedAt: _start,
      workoutExerciseId: entryId,
      setNumber: n,
      reps: reps,
      weightKg: kg,
      isWarmup: false,
    );

/// A finished free workout: bench 3 sets (10, 8, 8) and treadmill.
WorkoutDetail _pecho() {
  WorkoutExercise entry(String id, String exerciseId, int order) =>
      WorkoutExercise(
        id: id,
        createdAt: _start,
        updatedAt: _start,
        workoutId: 'w-pecho',
        exerciseId: exerciseId,
        orderIndex: order,
      );
  return WorkoutDetail(
    workout: Workout(
      id: 'w-pecho',
      createdAt: _start,
      updatedAt: _start,
      name: 'Pecho y cardio',
      startedAt: _start,
      endedAt: _start.add(const Duration(minutes: 50)),
    ),
    exercises: [
      WorkoutExerciseDetail(
        entry: entry('e1', 'bench', 0),
        exercise: fakeCatalog.firstWhere((e) => e.id == 'bench'),
        sets: [
          _set('s1', 'e1', 1, 10, 60),
          _set('s2', 'e1', 2, 8, 60),
          _set('s3', 'e1', 3, 8, 60),
        ],
      ),
      WorkoutExerciseDetail(
        entry: entry('e2', 'treadmill', 1),
        exercise: fakeCatalog.firstWhere((e) => e.id == 'treadmill'),
        sets: const [],
      ),
    ],
  );
}

void main() {
  void bigScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
  }

  Future<(FakeWorkoutRepository, FakeRoutineRepository)> pumpDetail(
    WidgetTester tester, {
    FakeRoutineRepository? routines,
  }) async {
    bigScreen(tester);
    final workouts = FakeWorkoutRepository(details: {'w-pecho': _pecho()});
    routines ??= FakeRoutineRepository();
    await pumpScreen(
      tester,
      const WorkoutDetailScreen(workoutId: 'w-pecho'),
      workouts: workouts,
      routines: routines,
    );
    return (workouts, routines);
  }

  testWidgets('repeat starts a workout with the same exercises', (
    tester,
  ) async {
    final (workouts, _) = await pumpDetail(tester);

    await tester.tap(find.text('Repetir'));
    await settle(tester);

    expect(workouts.entryIds, hasLength(2));
    expect(find.text('Press de banca'), findsOneWidget);
    expect(find.text('Caminadora'), findsOneWidget);
    // The target comes from what was done: 3 sets of 8–10.
    expect(find.textContaining('Objetivo: 3 × 8–10'), findsOneWidget);
    expect(find.textContaining('Objetivo: 1 serie'), findsOneWidget);
  });

  testWidgets('without a routine, saving creates a new one', (tester) async {
    final (_, routines) = await pumpDetail(tester);

    await tester.tap(find.text('Guardar rutina'));
    await settle(tester);
    // No radio buttons: the only option is a new routine.
    expect(find.text('Crear una rutina nueva'), findsNothing);
    expect(find.text('Mi rutina'), findsOneWidget);
    await tester.tap(find.text('Guardar'));
    await settle(tester);

    final draft = routines.savedDrafts.single;
    expect(draft.name, 'Mi rutina');
    final day = draft.days.single;
    expect(day.name, 'Pecho y cardio');
    expect(day.exercises.map((e) => (e.sets, e.repsMin, e.repsMax)), [
      (3, 8, 10),
      (1, 0, 0),
    ]);
    expect(find.text('Guardado en «Mi rutina»'), findsOneWidget);
  });

  testWidgets('with a routine, saving adds a day to it', (tester) async {
    final (_, routines) = await pumpDetail(
      tester,
      routines: FakeRoutineRepository.withRoutine(),
    );

    await tester.tap(find.text('Guardar rutina'));
    await settle(tester);
    expect(
      find.text('Agregar como día a «Recomposición · 2 días»'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), 'Pecho');
    await tester.tap(find.text('Guardar'));
    await settle(tester);

    expect(routines.addedDays.single.name, 'Pecho');
    expect(routines.active!.days, hasLength(3));
    expect(routines.savedDrafts, isEmpty);
  });

  testWidgets('with a routine, can also create a new one', (tester) async {
    final (_, routines) = await pumpDetail(
      tester,
      routines: FakeRoutineRepository.withRoutine(),
    );

    await tester.tap(find.text('Guardar rutina'));
    await settle(tester);
    await tester.tap(find.text('Crear una rutina nueva'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).last, 'Push');
    await tester.tap(find.text('Guardar'));
    await settle(tester);

    expect(routines.savedDrafts.single.name, 'Push');
    expect(routines.addedDays, isEmpty);
  });

  testWidgets('my routines: switch to an old routine', (tester) async {
    bigScreen(tester);
    final routines = FakeRoutineRepository.withRoutine();
    await routines.saveRoutine(
      const RoutineDraft(
        name: 'Nueva',
        days: [RoutineDayDraft(name: 'Día único', exercises: [])],
      ),
    );
    await pumpScreen(
      tester,
      const RoutineScreen(),
      workouts: FakeWorkoutRepository(),
      routines: routines,
    );
    expect(find.text('Nueva'), findsOneWidget); // app bar title

    await tester.tap(find.byIcon(Icons.more_vert).first);
    await settle(tester);
    await tester.tap(find.text('Mis rutinas'));
    await settle(tester);
    expect(find.byType(MyRoutinesScreen), findsOneWidget);
    expect(find.text('1 día · En uso'), findsOneWidget);
    expect(find.text('2 días'), findsOneWidget);

    await tester.tap(find.text('Recomposición · 2 días'));
    await settle(tester);
    await settle(tester);

    expect(routines.active!.routine.name, 'Recomposición · 2 días');
    expect(find.text('Ahora usas «Recomposición · 2 días»'), findsOneWidget);
    expect(find.text('Cuerpo completo A'), findsOneWidget);
  });

  testWidgets('removes a day from the routine', (tester) async {
    bigScreen(tester);
    final routines = FakeRoutineRepository.withRoutine();
    await pumpScreen(
      tester,
      const RoutineScreen(),
      workouts: FakeWorkoutRepository(),
      routines: routines,
    );

    final dayMenu = find.descendant(
      of: find.ancestor(
        of: find.text('Cuerpo completo B'),
        matching: find.byType(Card),
      ),
      matching: find.byIcon(Icons.more_vert),
    );
    await tester.tap(dayMenu);
    await settle(tester);
    await tester.tap(find.text('Quitar este día'));
    await settle(tester);
    await tester.tap(find.text('Quitar'));
    await settle(tester);

    expect(routines.active!.days.map((d) => d.day.name), ['Cuerpo completo A']);
    // The last day can't be removed.
    expect(
      find.descendant(
        of: find.byType(Card),
        matching: find.byIcon(Icons.more_vert),
      ),
      findsNothing,
    );
  });
}
