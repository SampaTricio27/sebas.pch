import 'package:gym_app/features/history/presentation/workout_detail_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/widgets/elapsed_time_text.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_workout_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('start, finish and come back home', (tester) async {
    final repo = FakeWorkoutRepository();
    await pumpApp(tester, workouts: repo);
    expect(find.text('Empezar entrenamiento'), findsOneWidget);

    await tester.tap(find.text('Empezar entrenamiento'));
    await settle(tester);

    // Active workout screen: stopwatch running and empty state.
    expect(find.text('Entrenamiento'), findsOneWidget);
    expect(find.byType(ElapsedTimeText), findsOneWidget);
    expect(find.text('Todavía no has agregado ejercicios.'), findsOneWidget);

    await tester.tap(find.text('Terminar'));
    await settle(tester);
    expect(find.text('¿Terminar entrenamiento?'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Terminar'),
      ),
    );
    await settle(tester);

    expect(repo.finishedIds, ['w1']);
    expect(find.text('¡Entrenamiento guardado!'), findsOneWidget);
    // The finished workout opens (with its analysis); back goes home.
    expect(find.byType(WorkoutDetailScreen), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.text('Empezar entrenamiento'), findsOneWidget);
  });

  testWidgets('cancelling the dialog keeps the workout going', (tester) async {
    final repo = FakeWorkoutRepository();
    await pumpApp(tester, workouts: repo);
    await tester.tap(find.text('Empezar entrenamiento'));
    await settle(tester);

    await tester.tap(find.text('Terminar'));
    await settle(tester);
    await tester.tap(find.text('Cancelar'));
    await settle(tester);

    expect(repo.finishedIds, isEmpty);
    expect(find.text('Todavía no has agregado ejercicios.'), findsOneWidget);

    // Leave the screen so its stopwatch timer is disposed.
    await tester.tap(find.byType(BackButton));
    await settle(tester);
  });

  testWidgets('a workout in progress shows "Continuar"', (tester) async {
    final repo = FakeWorkoutRepository(
      activeWorkout: FakeWorkoutRepository.newWorkout(),
    );
    await pumpApp(tester, workouts: repo);

    expect(find.text('Continuar entrenamiento'), findsOneWidget);
    expect(find.textContaining('En curso desde las'), findsOneWidget);
  });

  testWidgets('discard asks for confirmation', (tester) async {
    final repo = FakeWorkoutRepository();
    await pumpApp(tester, workouts: repo);
    await tester.tap(find.text('Empezar entrenamiento'));
    await settle(tester);

    await tester.tap(find.byIcon(Icons.more_vert));
    await settle(tester);
    await tester.tap(find.text('Descartar entrenamiento'));
    await settle(tester);
    await tester.tap(find.text('Descartar'));
    await settle(tester);

    expect(repo.discardedIds, ['w1']);
    expect(find.text('Entrenamiento descartado'), findsOneWidget);
    expect(find.text('Empezar entrenamiento'), findsOneWidget);
  });
}
