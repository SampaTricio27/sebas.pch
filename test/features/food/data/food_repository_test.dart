import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/app_database.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/features/food/data/food_catalog.dart';
import 'package:gym_app/features/food/data/food_repository.dart';
import 'package:gym_app/features/food/domain/nutrients.dart';

void main() {
  late AppDatabase db;
  late FoodRepository repo;
  late DateTime now;

  final arepa = foodCatalog.firstWhere((f) => f.name == 'Arepa asada sola');

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 14, 8); // local 8 am
    repo = FoodRepository(db, clock: () => now);
  });

  tearDown(() => db.close());

  test('logging copies name and total nutrients', () async {
    await repo.logFood(arepa, servings: 2, meal: Meal.breakfast);

    final entries = await repo.watchDay(now).first;
    expect(entries, hasLength(1));
    final entry = entries.single;
    expect(entry.foodName, 'Arepa asada sola');
    expect(entry.servingName, '1 arepa mediana');
    expect(entry.servings, 2);
    expect(entry.meal, Meal.breakfast);
    expect(entry.nutrients, arepa.perServing * 2);
    expect(entry.eatenAt.isUtc, isTrue);
  });

  test('a day only shows its own local entries', () async {
    await repo.logFood(arepa, servings: 1, meal: Meal.breakfast);
    await repo.logFood(
      arepa,
      servings: 1,
      meal: Meal.dinner,
      eatenAt: DateTime(2026, 12, 13, 23, 30), // yesterday
    );
    await repo.logFood(
      arepa,
      servings: 1,
      meal: Meal.breakfast,
      eatenAt: DateTime(2026, 12, 15, 0, 10), // tomorrow
    );

    expect(await repo.watchDay(now).first, hasLength(1));
    expect(await repo.watchDay(DateTime(2026, 12, 13)).first, hasLength(1));
  });

  test('updating scales the saved copy', () async {
    final id = await repo.logFood(arepa, servings: 1, meal: Meal.lunch);
    await repo.updateEntry(id, servings: 1.5, meal: Meal.dinner);

    final entry = (await repo.watchDay(now).first).single;
    expect(entry.servings, 1.5);
    expect(entry.meal, Meal.dinner);
    expect(entry.nutrients.kcal, closeTo(arepa.perServing.kcal * 1.5, 0.001));
  });

  test('deleting hides the entry but keeps the row', () async {
    final id = await repo.logFood(arepa, servings: 1, meal: Meal.lunch);
    await repo.deleteEntry(id);

    expect(await repo.watchDay(now).first, isEmpty);
    final row = await db.select(db.foodLogEntries).getSingle();
    expect(row.deletedAt, isNotNull);
  });

  test('custom foods can be created and logged', () async {
    final food = await repo.createCustomFood(
      name: '  Empanada de la esquina ',
      servingName: '1 empanada',
      perServing: const Nutrients(
        kcal: 350,
        proteinG: 10,
        carbsG: 35,
        fatG: 19,
      ),
    );
    expect(food.name, 'Empanada de la esquina');
    expect(food.isCustom, isTrue);
    expect(food.servingGrams, isNull);

    final custom = await repo.watchCustomFoods().first;
    expect(custom.single.id, food.id);

    await repo.logFood(food, servings: 1, meal: Meal.snack);
    final entry = (await repo.watchDay(now).first).single;
    expect(entry.foodId, food.id);
    expect(entry.nutrients.kcal, 350);
  });
}
