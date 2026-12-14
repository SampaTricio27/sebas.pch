import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/features/nutrition/domain/nutrition_calculator.dart';

NutritionInput input({
  Sex sex = Sex.male,
  int age = 30,
  double heightCm = 180,
  double weightKg = 80,
  DailyActivity daily = DailyActivity.sitting,
  int days = 4,
  FitnessGoal goal = FitnessGoal.cut,
}) => NutritionInput(
  sex: sex,
  age: age,
  heightCm: heightCm,
  weightKg: weightKg,
  dailyActivity: daily,
  trainingDaysPerWeek: days,
  goal: goal,
);

void main() {
  test('Mifflin-St Jeor matches the published formula', () {
    // Man: 10·80 + 6.25·180 − 5·30 + 5 = 1780
    expect(basalMetabolicRate(input()), 1780);
    // Woman: 10·60 + 6.25·160 − 5·25 − 161 = 1314
    expect(
      basalMetabolicRate(
        input(sex: Sex.female, age: 25, heightCm: 160, weightKg: 60),
      ),
      1314,
    );
  });

  test('cut: 20 % deficit, high protein, macros add up', () {
    final plan = calculateNutritionPlan(input());
    // TDEE = 1780 × (1.2 + 4 × 0.05) = 2492
    expect(plan.tdee, 2490);
    expect(plan.targetCalories, 1990); // 2492 × 0.8 = 1993.6
    expect(plan.proteinG, 176); // 80 kg × 2.2
    expect(plan.fatG, 55); // 25 % of 1990 / 9
    expect(plan.carbsG, 198);
    expect(plan.weeklyChangeKg, closeTo(-0.46, 0.01));

    final kcalFromMacros = plan.proteinG * 4 + plan.fatG * 9 + plan.carbsG * 4;
    expect(kcalFromMacros, closeTo(plan.targetCalories, 5));
  });

  test('each goal moves the target the right way', () {
    int target(FitnessGoal goal) =>
        calculateNutritionPlan(input(goal: goal)).targetCalories;
    final maintain = target(FitnessGoal.maintain);
    expect(target(FitnessGoal.cut), lessThan(target(FitnessGoal.recomp)));
    expect(target(FitnessGoal.recomp), lessThan(maintain));
    expect(target(FitnessGoal.bulk), greaterThan(maintain));
  });

  test('more training days means more calories', () {
    final two = calculateNutritionPlan(input(days: 2)).tdee;
    final five = calculateNutritionPlan(input(days: 5)).tdee;
    expect(five, greaterThan(two));
  });

  test('overweight people get protein from an adjusted weight', () {
    // 170 cm: weight at BMI 25 = 72.25 kg; 120 kg → 72.25 + 0.4 × 47.75
    expect(referenceWeightKg(120, 170), closeTo(91.35, 0.01));
    expect(referenceWeightKg(65, 170), 65);
    final plan = calculateNutritionPlan(input(heightCm: 170, weightKg: 120));
    expect(plan.proteinG, 201); // 91.35 × 2.2, not 120 × 2.2 = 264
  });

  test('teenagers never get a deficit', () {
    final plan = calculateNutritionPlan(input(age: 16));
    expect(plan.adjustedForMinor, isTrue);
    expect(plan.targetCalories, plan.tdee);
    expect(plan.weeklyChangeKg, closeTo(0, 0.01));

    final bulk = calculateNutritionPlan(input(age: 16, goal: FitnessGoal.bulk));
    expect(bulk.adjustedForMinor, isFalse);
  });

  test('never below the safe minimum', () {
    final plan = calculateNutritionPlan(
      input(sex: Sex.female, age: 60, heightCm: 150, weightKg: 45, days: 0),
    );
    expect(plan.targetCalories, 1200);
    expect(plan.raisedToMinimum, isTrue);
  });
}
