import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/core/utils/number_format.dart';
import 'package:gym_app/features/nutrition/domain/nutrition_calculator.dart';
import 'package:gym_app/features/nutrition/presentation/nutrition_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_profile_repository.dart';
import '../../../helpers/fake_workout_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  Future<FakeProfileRepository> pumpNutrition(
    WidgetTester tester,
    FakeProfileRepository profile,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await pumpScreen(
      tester,
      const NutritionScreen(),
      workouts: FakeWorkoutRepository(),
      profile: profile,
    );
    // The diary («Hoy») opens first; these tests are about the plan.
    await tester.tap(find.text('Mi plan'));
    await settle(tester);
    return profile;
  }

  testWidgets('shows the plan calculated from the profile', (tester) async {
    await pumpNutrition(
      tester,
      FakeProfileRepository.withProfile(goal: FitnessGoal.cut, weightKg: 80),
    );

    final profile = fakeProfile(goal: FitnessGoal.cut);
    final expected = calculateNutritionPlan(
      NutritionInput(
        sex: profile.sex,
        age: DateTime.now().year - profile.birthYear,
        heightCm: profile.heightCm,
        weightKg: 80,
        dailyActivity: profile.dailyActivity,
        trainingDaysPerWeek: profile.trainingDaysPerWeek,
        goal: FitnessGoal.cut,
      ),
    );

    expect(find.text('Definición'), findsOneWidget);
    expect(
      find.text('${formatThousands(expected.targetCalories)} kcal al día'),
      findsOneWidget,
    );
    expect(find.text('${expected.proteinG} g'), findsOneWidget);
    expect(find.text('80 kg'), findsOneWidget);
    // Tips for the goal.
    expect(find.textContaining('empanada frita'), findsOneWidget);
  });

  testWidgets('logging a weight recalculates the plan', (tester) async {
    final profile = await pumpNutrition(
      tester,
      FakeProfileRepository.withProfile(weightKg: 80),
    );

    await tester.tap(find.text('Registrar peso'));
    await settle(tester);
    await tester.enterText(find.byType(TextFormField), '78,4');
    await tester.tap(find.text('Guardar'));
    await settle(tester);

    expect(profile.loggedWeights, [78.4]);
    expect(find.text('78,4 kg'), findsOneWidget);
    expect(find.text('Peso guardado'), findsOneWidget);
  });

  testWidgets('without a profile, invites to create the plan', (tester) async {
    await pumpNutrition(tester, FakeProfileRepository());
    expect(find.text('Crea tu plan'), findsWidgets);

    await tester.tap(find.widgetWithText(FilledButton, 'Crea tu plan'));
    await settle(tester);
    expect(find.text('¿Cuál es tu objetivo?'), findsOneWidget);
  });

  testWidgets('teenagers see the safety note', (tester) async {
    await pumpNutrition(
      tester,
      FakeProfileRepository(ProfileSnapshotBuilder.teen(goal: FitnessGoal.cut)),
    );
    expect(find.textContaining('Eres menor de edad'), findsOneWidget);
  });
}
