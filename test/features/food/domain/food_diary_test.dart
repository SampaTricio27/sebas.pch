import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/features/food/domain/food_diary.dart';
import 'package:gym_app/features/food/domain/nutrients.dart';

class _Part implements MealPart {
  _Part(this.meal, double kcal)
    : nutrients = Nutrients(kcal: kcal, proteinG: 1, carbsG: 2, fatG: 3);
  @override
  final Meal meal;
  @override
  final Nutrients nutrients;
}

void main() {
  test('nutrients add and scale', () {
    const a = Nutrients(kcal: 100, proteinG: 10, carbsG: 5, fatG: 2);
    expect(
      a + a,
      const Nutrients(kcal: 200, proteinG: 20, carbsG: 10, fatG: 4),
    );
    expect(
      a * 1.5,
      const Nutrients(kcal: 150, proteinG: 15, carbsG: 7.5, fatG: 3),
    );
  });

  test('meal suggested by the hour', () {
    DateTime at(int h) => DateTime(2026, 12, 14, h);
    expect(mealForTime(at(7)), Meal.breakfast);
    expect(mealForTime(at(12)), Meal.lunch);
    expect(mealForTime(at(16)), Meal.snack);
    expect(mealForTime(at(20)), Meal.dinner);
    expect(mealForTime(at(2)), Meal.dinner); // late night snack-dinner
  });

  test('day intake sums everything and each meal', () {
    final day = DayIntake([
      _Part(Meal.breakfast, 300),
      _Part(Meal.breakfast, 200),
      _Part(Meal.dinner, 600),
    ]);
    expect(day.total.kcal, 1100);
    expect(day.total.proteinG, 3);
    expect(day.byMeal[Meal.breakfast]!.kcal, 500);
    expect(day.byMeal[Meal.lunch], Nutrients.zero);
  });

  test('progress is clamped and safe with no target', () {
    expect(progressOf(500, 2000), 0.25);
    expect(progressOf(3000, 2000), 1);
    expect(progressOf(100, 0), 0);
  });
}
