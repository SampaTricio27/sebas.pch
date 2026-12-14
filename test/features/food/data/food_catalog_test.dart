import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/food/data/food_catalog.dart';

void main() {
  test('catalog has Venezuelan staples', () {
    final names = foodCatalog.map((f) => f.name).join(' | ');
    for (final dish in [
      'Arepa',
      'Cachapa',
      'Pabellón',
      'Empanada',
      'Hallaca',
    ]) {
      expect(names, contains(dish));
    }
  });

  test('ids and names are unique', () {
    expect(foodCatalog.map((f) => f.id).toSet(), hasLength(foodCatalog.length));
    expect(
      foodCatalog.map((f) => f.name).toSet(),
      hasLength(foodCatalog.length),
    );
  });

  test('ids are stable', () {
    expect(catalogFoodId('arepa_plain'), catalogFoodId('arepa_plain'));
    expect(foodCatalog.first.id, catalogFoodId('arepa_plain'));
  });

  // Catches typos: calories must roughly match 4/4/9 kcal per gram of
  // protein/carbs/fat (fiber makes fruits a bit lower).
  test('calories match the macros', () {
    for (final food in foodCatalog) {
      final n = food.perServing;
      final diff = (n.kcalFromMacros - n.kcal).abs() / n.kcal;
      expect(diff, lessThan(0.15), reason: '${food.name}: $n');
    }
  });
}
