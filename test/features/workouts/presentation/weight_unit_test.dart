import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/core/utils/weight_units.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_settings_repository.dart';
import '../../../helpers/fake_workout_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  test('conversion between kg and lb', () {
    expect(WeightUnit.lb.fromKg(45.359237), closeTo(100, 1e-9));
    expect(WeightUnit.lb.toKg(135), closeTo(61.2349, 1e-4));
    expect(WeightUnit.kg.fromKg(60), 60);
    expect(WeightUnit.lb.step, 5);
  });

  late FakeWorkoutRepository repo;
  late FakeSettingsRepository settings;

  Future<void> openSquat(WidgetTester tester, WeightUnit unit) async {
    repo = FakeWorkoutRepository();
    settings = FakeSettingsRepository(weightUnit: unit);
    await pumpApp(tester, workouts: repo, settings: settings);
    await tester.tap(find.text('Empezar entrenamiento'));
    await settle(tester);
    await tester.tap(find.text('Agregar ejercicio'));
    await settle(tester);
    await tester.tap(find.text('Sentadilla con barra'));
    await settle(tester);
  }

  Future<void> leave(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await settle(tester);
  }

  testWidgets('typing in lb stores kg and shows lb', (tester) async {
    await openSquat(tester, WeightUnit.lb);

    await tester.tap(find.text('Agregar serie'));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Peso (lb)'),
      '135',
    );
    await tester.tap(find.text('Guardar'));
    await settle(tester);

    expect(repo.sets.single.weightKg, closeTo(61.2349, 1e-4));
    expect(find.text('135'), findsOneWidget); // shown back in lb
    await leave(tester);
  });

  testWidgets('the menu switches the unit everywhere', (tester) async {
    await openSquat(tester, WeightUnit.kg);
    await tester.tap(find.text('Agregar serie'));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Peso (kg)'),
      '100',
    );
    await tester.tap(find.text('Guardar'));
    await settle(tester);
    expect(find.text('100'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.more_vert),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Cambiar a libras'));
    await settle(tester);
    expect(settings.weightUnit, WeightUnit.lb);
    expect(find.text('220,46'), findsOneWidget);
    expect(repo.sets.single.weightKg, 100); // the stored value never changes
    await leave(tester);
  });

  testWidgets('switching unit inside the editor converts the number', (
    tester,
  ) async {
    await openSquat(tester, WeightUnit.kg);
    await tester.tap(find.text('Agregar serie'));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Peso (kg)'),
      '20',
    );
    await tester.tap(find.widgetWithText(SegmentedButton<WeightUnit>, 'lb'));
    await settle(tester);

    expect(find.widgetWithText(TextFormField, 'Peso (lb)'), findsOneWidget);
    expect(find.text('44,09'), findsOneWidget);
    expect(settings.weightUnit, WeightUnit.lb);

    await tester.tap(find.text('Guardar'));
    await settle(tester);
    expect(repo.sets.single.weightKg, closeTo(20, 0.01));
    await leave(tester);
  });
}
