import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_profile_repository.dart';
import '../../../helpers/fake_workout_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late FakeProfileRepository profile;

  Future<void> pumpNewUser(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    profile = FakeProfileRepository();
    await pumpApp(tester, workouts: FakeWorkoutRepository(), profile: profile);
  }

  testWidgets('a new user answers the questionnaire and sees the app', (
    tester,
  ) async {
    await pumpNewUser(tester);
    expect(find.text('¿Cuál es tu objetivo?'), findsOneWidget);

    // Step 1: nothing selected -> "Siguiente" disabled.
    final next = find.widgetWithText(FilledButton, 'Siguiente');
    expect(tester.widget<FilledButton>(next).onPressed, isNull);
    await tester.tap(find.text('Recomposición'));
    await settle(tester);
    await tester.tap(next);
    await settle(tester);

    // Step 2: invalid height is rejected.
    expect(find.text('Sobre ti'), findsOneWidget);
    await tester.tap(find.text('Mujer'));
    await tester.enterText(find.widgetWithText(TextFormField, 'Edad'), '22');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Estatura (cm)'),
      '50',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Peso (kg)'),
      '58,5',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Siguiente'));
    await settle(tester);
    expect(find.text('Debe estar entre 120 y 230'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Estatura (cm)'),
      '162',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Siguiente'));
    await settle(tester);

    // Step 3.
    expect(find.text('Tu actividad'), findsOneWidget);
    await tester.tap(find.text('Paso el día de pie o caminando'));
    await tester.tap(find.text('4'));
    await tester.tap(find.text('Casa'));
    await settle(tester);
    await tester.tap(find.text('Ver mi plan'));
    await settle(tester);

    final saved = profile.savedInputs.single;
    expect(saved.goal, FitnessGoal.recomp);
    expect(saved.sex, Sex.female);
    expect(saved.birthYear, DateTime.now().year - 22);
    expect(saved.heightCm, 162);
    expect(saved.weightKg, 58.5);
    expect(saved.dailyActivity, DailyActivity.onFeet);
    expect(saved.trainingDaysPerWeek, 4);
    expect(saved.trainingLocation, TrainingLocation.home);

    // The questionnaire is gone: the normal app with its tabs is shown.
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('"Ahora no" skips the welcome', (tester) async {
    await pumpNewUser(tester);
    await tester.tap(find.text('Ahora no'));
    await settle(tester);

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Empezar entrenamiento'), findsOneWidget);
  });

  testWidgets('users with workouts are not interrupted', (tester) async {
    await pumpApp(
      tester,
      workouts: FakeWorkoutRepository(
        activeWorkout: FakeWorkoutRepository.newWorkout(),
      ),
      profile: FakeProfileRepository(),
    );
    // A workout in progress means the user already uses the app.
    expect(find.text('¿Cuál es tu objetivo?'), findsNothing);
    expect(find.text('Continuar entrenamiento'), findsOneWidget);
  });
}
