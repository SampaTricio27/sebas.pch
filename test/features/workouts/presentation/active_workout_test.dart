import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_workout_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late FakeWorkoutRepository repo;

  Future<void> openWorkout(WidgetTester tester) async {
    repo = FakeWorkoutRepository();
    await pumpApp(tester, workouts: repo);
    await tester.tap(find.text('Empezar entrenamiento'));
    await settle(tester);
  }

  Future<void> addExercise(WidgetTester tester, String search) async {
    await tester.tap(find.text('Agregar ejercicio'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), search);
    await settle(tester);
  }

  /// Leaves the screen so the stopwatch timer is disposed.
  Future<void> leave(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await settle(tester);
  }

  testWidgets('search without accents finds the exercise', (tester) async {
    await openWorkout(tester);
    await addExercise(tester, 'banca');

    expect(find.text('Press de banca'), findsOneWidget);
    expect(find.text('Sentadilla con barra'), findsNothing);
    expect(find.text('Pecho'), findsOneWidget); // muscle section header

    await tester.tap(find.text('Press de banca'));
    await settle(tester);

    expect(find.text('Press de banca'), findsOneWidget);
    expect(find.text('Agregar serie'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('add a set, then the next one copies it', (tester) async {
    await openWorkout(tester);
    await addExercise(tester, 'sentadilla');
    await tester.tap(find.text('Sentadilla con barra'));
    await settle(tester);

    // First set: defaults are 0 kg and 10 reps; type 62,5 kg.
    await tester.tap(find.text('Agregar serie'));
    await settle(tester);
    expect(find.text('Nueva serie'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Peso (kg)'),
      '62,5',
    );
    await tester.tap(find.text('Guardar'));
    await settle(tester);

    expect(repo.sets.single.weightKg, 62.5);
    expect(repo.sets.single.reps, 10);
    expect(find.text('62,5'), findsOneWidget);

    // Second set starts from the previous values; press + on reps once.
    await tester.tap(find.text('Agregar serie'));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.add).last);
    await tester.tap(find.text('Guardar'));
    await settle(tester);

    expect(repo.sets.map((s) => (s.setNumber, s.weightKg, s.reps)), [
      (1, 62.5, 10),
      (2, 62.5, 11),
    ]);
    await leave(tester);
  });

  testWidgets('tap a set to edit it or delete it', (tester) async {
    await openWorkout(tester);
    await addExercise(tester, 'remo');
    await tester.tap(find.text('Remo con barra'));
    await settle(tester);
    await tester.tap(find.text('Agregar serie'));
    await settle(tester);
    await tester.tap(find.text('Guardar'));
    await settle(tester);

    await tester.tap(find.text('10')); // reps cell of set 1
    await settle(tester);
    expect(find.text('Serie 1'), findsOneWidget);
    await tester.tap(find.text('Borrar'));
    await settle(tester);

    expect(repo.sets, isEmpty);
    expect(find.text('Serie borrada'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('swipe left deletes a set', (tester) async {
    await openWorkout(tester);
    await addExercise(tester, 'remo');
    await tester.tap(find.text('Remo con barra'));
    await settle(tester);
    await tester.tap(find.text('Agregar serie'));
    await settle(tester);
    await tester.tap(find.text('Guardar'));
    await settle(tester);

    await tester.drag(find.byType(Dismissible).first, const Offset(-500, 0));
    // Two animations run one after the other: slide out, then shrink.
    await settle(tester);
    await settle(tester);

    expect(repo.sets, isEmpty);
    // (The SnackBar is also a Dismissible, so look only inside the card.)
    expect(
      find.descendant(
        of: find.byType(Card),
        matching: find.byType(Dismissible),
      ),
      findsNothing,
    );
    expect(find.text('Serie borrada'), findsOneWidget);
    await leave(tester);
  });
}
