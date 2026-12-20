import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/core/database/seed/default_exercises.dart';
import 'package:gym_app/features/routines/presentation/routine_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_profile_repository.dart';
import '../../../helpers/fake_routine_repository.dart';
import '../../../helpers/fake_workout_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  void bigScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
  }

  testWidgets('creates a routine from the profile', (tester) async {
    bigScreen(tester);
    final routines = FakeRoutineRepository();
    await pumpScreen(
      tester,
      const RoutineScreen(),
      workouts: FakeWorkoutRepository(),
      profile: FakeProfileRepository.withProfile(goal: FitnessGoal.recomp),
      routines: routines,
    );

    await tester.tap(find.text('Crear mi rutina'));
    await settle(tester);

    // The fake profile: beginner, 3 days, gym.
    final draft = routines.savedDrafts.single;
    expect(draft.name, 'Recomposición · 3 días');
    expect(draft.days.map((d) => d.name), [
      'Cuerpo completo A',
      'Cuerpo completo B',
      'Cuerpo completo C',
    ]);
    expect(
      draft.days.first.exercises.first.exerciseId,
      defaultExerciseId('squat'),
    );
    expect(find.text('¡Rutina lista!'), findsOneWidget);
    expect(find.text('Hoy te toca'), findsOneWidget);
  });

  testWidgets('a preset creates a home routine', (tester) async {
    bigScreen(tester);
    final routines = FakeRoutineRepository();
    await pumpScreen(
      tester,
      const RoutineScreen(),
      workouts: FakeWorkoutRepository(),
      routines: routines,
    );

    await tester.tap(find.text('En casa sin equipos'));
    await settle(tester);

    final draft = routines.savedDrafts.single;
    expect(draft.name, 'En casa sin equipos');
    final keys = draft.days.first.exercises.map((e) => e.exerciseId);
    expect(keys, contains(defaultExerciseId('push_up')));
  });

  testWidgets('without a profile, asks for it first', (tester) async {
    bigScreen(tester);
    await pumpScreen(
      tester,
      const RoutineScreen(),
      workouts: FakeWorkoutRepository(),
      profile: FakeProfileRepository(),
    );
    await tester.tap(find.text('Primero cuéntanos tu objetivo'));
    await settle(tester);
    expect(find.text('¿Cuál es tu objetivo?'), findsOneWidget);
  });

  testWidgets('shows the next day first; the last trained one goes after', (
    tester,
  ) async {
    bigScreen(tester);
    final routines = FakeRoutineRepository.withRoutine();
    final workouts = FakeWorkoutRepository()
      ..lastRoutineDayId = routines.active!.days.first.day.id;
    await pumpScreen(
      tester,
      const RoutineScreen(),
      workouts: workouts,
      routines: routines,
    );

    final nextTitle = find.text('Hoy te toca');
    final dayB = find.text('Cuerpo completo B');
    final dayA = find.text('Cuerpo completo A');
    expect(nextTitle, findsOneWidget);
    expect(tester.getTopLeft(dayB).dy, lessThan(tester.getTopLeft(dayA).dy));
    expect(find.text('3 × 8–12 · descanso 2:30'), findsWidgets);
  });

  testWidgets('change routine shows the options again', (tester) async {
    bigScreen(tester);
    await pumpScreen(
      tester,
      const RoutineScreen(),
      workouts: FakeWorkoutRepository(),
      routines: FakeRoutineRepository.withRoutine(),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.more_vert),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Cambiar rutina'));
    await settle(tester);
    expect(find.text('Rutinas prediseñadas'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.text('Cuerpo completo A'), findsOneWidget);
  });
}
