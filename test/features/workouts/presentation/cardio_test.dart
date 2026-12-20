import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_workout_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late FakeWorkoutRepository repo;

  Future<void> openWith(WidgetTester tester, String exercise) async {
    repo = FakeWorkoutRepository();
    await pumpApp(tester, workouts: repo);
    await tester.tap(find.text('Empezar entrenamiento'));
    await settle(tester);
    await tester.tap(find.text('Agregar ejercicio'));
    await settle(tester);
    await tester.tap(find.text(exercise));
    await settle(tester);
  }

  Future<void> leave(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await settle(tester);
  }

  testWidgets('cardio: minutes and optional km', (tester) async {
    await openWith(tester, 'Caminadora');

    await tester.tap(find.text('Agregar serie'));
    await settle(tester);
    // Starts at 20 minutes; + adds 5.
    expect(find.widgetWithText(TextFormField, 'Minutos'), findsOneWidget);
    await tester.tap(
      find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byIcon(Icons.add),
          )
          .first,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Distancia en km (opcional)'),
      '3,2',
    );
    await tester.tap(find.text('Guardar'));
    await settle(tester);

    final set = repo.sets.single;
    expect(set.durationSeconds, 25 * 60);
    expect(set.distanceKm, 3.2);
    expect(set.reps, 0);
    // Table: time and km columns.
    expect(find.text('Tiempo'), findsOneWidget);
    expect(find.text('25:00'), findsOneWidget);
    expect(find.text('3,2'), findsOneWidget);

    // Edit: clear the distance.
    await tester.tap(find.text('25:00'));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Distancia en km (opcional)'),
      '',
    );
    await tester.tap(find.text('Guardar'));
    await settle(tester);
    expect(repo.sets.single.distanceKm, isNull);
    expect(find.text('—'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('plank: seconds, shown as minutes after 60', (tester) async {
    await openWith(tester, 'Plancha');

    await tester.tap(find.text('Agregar serie'));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Segundos'),
      '90',
    );
    await settle(tester);
    expect(find.text('= 1:30'), findsOneWidget);
    expect(find.textContaining('Distancia'), findsNothing);
    await tester.tap(find.text('Guardar'));
    await settle(tester);

    expect(repo.sets.single.durationSeconds, 90);
    expect(find.text('01:30'), findsOneWidget);
    await leave(tester);
  });
}
