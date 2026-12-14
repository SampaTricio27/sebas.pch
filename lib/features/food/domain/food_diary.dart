import '../../../core/database/enums.dart';
import 'nutrients.dart';

/// The meal suggested when logging at [localTime].
Meal mealForTime(DateTime localTime) {
  final hour = localTime.hour;
  if (hour >= 5 && hour < 11) return Meal.breakfast;
  if (hour >= 11 && hour < 15) return Meal.lunch;
  if (hour >= 15 && hour < 19) return Meal.snack;
  return Meal.dinner;
}

/// Anything with nutrients and a meal (diary entries, also in tests).
abstract interface class MealPart {
  Meal get meal;
  Nutrients get nutrients;
}

/// Totals of one day.
class DayIntake {
  DayIntake(Iterable<MealPart> parts)
    : total = parts.fold(Nutrients.zero, (sum, p) => sum + p.nutrients),
      byMeal = {
        for (final meal in Meal.values)
          meal: parts
              .where((p) => p.meal == meal)
              .fold(Nutrients.zero, (sum, p) => sum + p.nutrients),
      };

  final Nutrients total;
  final Map<Meal, Nutrients> byMeal;
}

/// Fraction of [target] reached, for progress bars (0..1, never NaN).
double progressOf(double value, double target) {
  if (target <= 0) return 0;
  return (value / target).clamp(0, 1).toDouble();
}
