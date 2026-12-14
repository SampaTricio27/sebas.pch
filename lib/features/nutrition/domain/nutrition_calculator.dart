import '../../../core/database/enums.dart';

/// Everything the calculator needs. Plain values: no database, no Flutter.
class NutritionInput {
  const NutritionInput({
    required this.sex,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.dailyActivity,
    required this.trainingDaysPerWeek,
    required this.goal,
  });

  final Sex sex;
  final int age;
  final double heightCm;
  final double weightKg;
  final DailyActivity dailyActivity;
  final int trainingDaysPerWeek;
  final FitnessGoal goal;
}

class NutritionPlan {
  const NutritionPlan({
    required this.bmr,
    required this.tdee,
    required this.targetCalories,
    required this.proteinG,
    required this.fatG,
    required this.carbsG,
    required this.weeklyChangeKg,
    required this.adjustedForMinor,
    required this.raisedToMinimum,
  });

  /// Calories burned at complete rest (basal metabolic rate).
  final int bmr;

  /// Calories burned in a normal day, training included (maintenance).
  final int tdee;

  /// Daily calories to eat for the goal.
  final int targetCalories;
  final int proteinG;
  final int fatG;
  final int carbsG;

  /// Expected change of body weight per week (negative = losing).
  final double weeklyChangeKg;

  /// Under 18: the deficit was removed (eat at maintenance at least).
  final bool adjustedForMinor;

  /// The target was below the safe minimum and was raised to it.
  final bool raisedToMinimum;
}

/// Calories in 1 kg of body fat (approximate, widely used).
const kcalPerKgOfFat = 7700;

/// Safe minimum without professional supervision.
int minimumCalories(Sex sex) => sex == Sex.male ? 1500 : 1200;

/// Mifflin-St Jeor: the most accurate formula when body fat is unknown.
double basalMetabolicRate(NutritionInput input) {
  final base = 10 * input.weightKg + 6.25 * input.heightCm - 5 * input.age;
  return input.sex == Sex.male ? base + 5 : base - 161;
}

/// Physical activity level (multiplies the BMR).
/// Daily life sets the base; each training day adds 0.05.
/// Equivalent to the classic table: sitting + 3–5 days ≈ 1.35–1.45,
/// on feet + 4 days ≈ 1.55, physical job + 6 days ≈ 1.8.
double activityFactor(DailyActivity daily, int trainingDaysPerWeek) {
  final base = switch (daily) {
    DailyActivity.sitting => 1.2,
    DailyActivity.onFeet => 1.35,
    DailyActivity.physicalJob => 1.5,
  };
  return base + 0.05 * trainingDaysPerWeek.clamp(0, 7);
}

/// How much to eat compared to maintenance, for each goal.
double goalFactor(FitnessGoal goal) => switch (goal) {
  FitnessGoal.cut => 0.80, // -20 %: ~0.5–1 % of body weight per week
  FitnessGoal.recomp => 0.90, // -10 %: slight deficit, lots of protein
  FitnessGoal.bulk => 1.10, // +10 %: lean bulk, less fat gained
  FitnessGoal.maintain => 1.0,
};

/// Protein in grams per kg of (reference) body weight.
double proteinPerKg(FitnessGoal goal) => switch (goal) {
  FitnessGoal.cut => 2.2, // protects muscle while in deficit
  FitnessGoal.recomp => 2.0,
  FitnessGoal.bulk => 1.8,
  FitnessGoal.maintain => 1.6,
};

/// Weight used for protein. With overweight (BMI > 25) we use an
/// "adjusted weight" (weight at BMI 25 + 40 % of the excess); otherwise a
/// 120 kg person would be told to eat 260 g of protein.
double referenceWeightKg(double weightKg, double heightCm) {
  final heightM = heightCm / 100;
  final weightAtBmi25 = 25 * heightM * heightM;
  if (weightKg <= weightAtBmi25) return weightKg;
  return weightAtBmi25 + 0.4 * (weightKg - weightAtBmi25);
}

NutritionPlan calculateNutritionPlan(NutritionInput input) {
  final bmr = basalMetabolicRate(input);
  final tdee =
      bmr * activityFactor(input.dailyActivity, input.trainingDaysPerWeek);

  var factor = goalFactor(input.goal);
  final isMinor = input.age < 18;
  final adjustedForMinor = isMinor && factor < 1;
  if (adjustedForMinor) factor = 1; // no deficits for teenagers

  var target = tdee * factor;
  final minimum = minimumCalories(input.sex);
  final raisedToMinimum = target < minimum;
  if (raisedToMinimum) target = minimum.toDouble();
  final targetCalories = _roundTo10(target);

  final refWeight = referenceWeightKg(input.weightKg, input.heightCm);
  final proteinG = (refWeight * proteinPerKg(input.goal)).round();

  // Fat: 25 % of calories, but never under 0.6 g/kg (needed for hormones).
  final fatG = [
    targetCalories * 0.25 / 9,
    refWeight * 0.6,
  ].reduce((a, b) => a > b ? a : b).round();

  // Carbohydrates: whatever calories are left.
  final carbsKcal = targetCalories - proteinG * 4 - fatG * 9;
  final carbsG = carbsKcal > 0 ? (carbsKcal / 4).round() : 0;

  return NutritionPlan(
    bmr: bmr.round(),
    tdee: _roundTo10(tdee),
    targetCalories: targetCalories,
    proteinG: proteinG,
    fatG: fatG,
    carbsG: carbsG,
    weeklyChangeKg: (targetCalories - tdee) * 7 / kcalPerKgOfFat,
    adjustedForMinor: adjustedForMinor,
    raisedToMinimum: raisedToMinimum,
  );
}

int _roundTo10(double value) => (value / 10).round() * 10;
