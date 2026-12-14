import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_routine_repository.dart';
import '../../../helpers/fake_workout_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('home suggests the next day and starts it with targets', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final workouts = FakeWorkoutRepository();
    await pumpApp(
      tester,
      workouts: workouts,
      routines: FakeRoutineRepository.withRoutine(),
    );

    // Home: next day card + free workout as secondary option.
    expect(find.text('Hoy te toca'), findsOneWidget);
    expect(find.text('Cuerpo completo A'), findsOneWidget);
    expect(find.text('Entrenamiento libre'), findsOneWidget);

    await tester.tap(find.text('Empezar'));
    await settle(tester);

    expect(workouts.startedFromRoutine.single, isNotNull);
    // The routine's exercises are already there, with their target.
    expect(find.text('Sentadilla con barra'), findsOneWidget);
    expect(find.text('Press de banca'), findsOneWidget);
    expect(find.textContaining('Objetivo: 3 × 8–12'), findsNWidgets(2));

    // First set starts at the bottom of the target range (8 reps).
    await tester.tap(find.text('Agregar serie').first);
    await settle(tester);
    expect(find.widgetWithText(TextFormField, '8'), findsOneWidget);
    await tester.tap(find.text('Guardar'));
    await settle(tester);

    await tester.tap(find.byType(BackButton));
    await settle(tester);
  });
}
