import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/database/enums.dart';
import '../domain/food_diary.dart';
import '../domain/food_item.dart';
import '../domain/nutrients.dart';

final foodRepositoryProvider = Provider<FoodRepository>(
  (ref) => FoodRepository(ref.watch(appDatabaseProvider)),
);

/// A diary row as the screens see it.
class DiaryEntry implements MealPart {
  const DiaryEntry({
    required this.id,
    required this.foodId,
    required this.foodName,
    required this.servingName,
    required this.servings,
    required this.meal,
    required this.eatenAt,
    required this.nutrients,
  });

  final String id;
  final String foodId;
  final String foodName;
  final String servingName;
  final double servings;
  @override
  final Meal meal;
  final DateTime eatenAt;

  /// Totals for [servings].
  @override
  final Nutrients nutrients;
}

class FoodRepository {
  FoodRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  DateTime _now() => _clock().toUtc();

  // ---------- Custom foods ----------

  Stream<List<FoodItem>> watchCustomFoods() {
    final query = _db.select(_db.customFoods)
      ..where((f) => f.deletedAt.isNull())
      ..orderBy([(f) => OrderingTerm.asc(f.name)]);
    return query.watch().map((rows) => rows.map(_toFoodItem).toList());
  }

  Future<FoodItem> createCustomFood({
    required String name,
    required String servingName,
    double? servingGrams,
    required Nutrients perServing,
  }) async {
    final now = _now();
    final row = await _db
        .into(_db.customFoods)
        .insertReturning(
          CustomFoodsCompanion.insert(
            name: name.trim(),
            servingName: servingName.trim(),
            servingGrams: Value(servingGrams),
            kcal: perServing.kcal,
            proteinG: perServing.proteinG,
            carbsG: perServing.carbsG,
            fatG: perServing.fatG,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return _toFoodItem(row);
  }

  FoodItem _toFoodItem(CustomFood row) => FoodItem(
    id: row.id,
    name: row.name,
    category: FoodCategory.other,
    servingName: row.servingName,
    servingGrams: row.servingGrams,
    perServing: Nutrients(
      kcal: row.kcal,
      proteinG: row.proteinG,
      carbsG: row.carbsG,
      fatG: row.fatG,
    ),
    isCustom: true,
  );

  // ---------- Diary ----------

  /// Entries of one *local* calendar day, oldest first.
  Stream<List<DiaryEntry>> watchDay(DateTime localDay) {
    final start = DateTime(localDay.year, localDay.month, localDay.day);
    final end = DateTime(localDay.year, localDay.month, localDay.day + 1);
    final query = _db.select(_db.foodLogEntries)
      ..where(
        (e) =>
            e.deletedAt.isNull() &
            e.eatenAt.isBiggerOrEqualValue(start.toUtc()) &
            e.eatenAt.isSmallerThanValue(end.toUtc()),
      )
      ..orderBy([(e) => OrderingTerm.asc(e.eatenAt)]);
    return query.watch().map((rows) => rows.map(_toDiaryEntry).toList());
  }

  /// Saves a copy of the food's name and nutrients (see `FoodLogEntries`).
  Future<String> logFood(
    FoodItem food, {
    required double servings,
    required Meal meal,
    DateTime? eatenAt,
  }) async {
    final now = _now();
    final total = food.nutrientsFor(servings);
    final row = await _db
        .into(_db.foodLogEntries)
        .insertReturning(
          FoodLogEntriesCompanion.insert(
            foodId: food.id,
            foodName: food.name,
            servingName: food.servingName,
            servings: servings,
            meal: meal,
            eatenAt: (eatenAt ?? now).toUtc(),
            kcal: total.kcal,
            proteinG: total.proteinG,
            carbsG: total.carbsG,
            fatG: total.fatG,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return row.id;
  }

  /// Changes the amount or the meal. Nutrients are scaled from the saved
  /// copy, not from the current catalog.
  Future<void> updateEntry(
    String id, {
    required double servings,
    required Meal meal,
  }) async {
    await _db.transaction(() async {
      final row = await (_db.select(
        _db.foodLogEntries,
      )..where((e) => e.id.equals(id))).getSingle();
      final factor = servings / row.servings;
      await (_db.update(
        _db.foodLogEntries,
      )..where((e) => e.id.equals(id))).write(
        FoodLogEntriesCompanion(
          servings: Value(servings),
          meal: Value(meal),
          kcal: Value(row.kcal * factor),
          proteinG: Value(row.proteinG * factor),
          carbsG: Value(row.carbsG * factor),
          fatG: Value(row.fatG * factor),
          updatedAt: Value(_now()),
        ),
      );
    });
  }

  Future<void> deleteEntry(String id) async {
    final now = _now();
    await (_db.update(_db.foodLogEntries)..where((e) => e.id.equals(id))).write(
      FoodLogEntriesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  DiaryEntry _toDiaryEntry(FoodLogEntry row) => DiaryEntry(
    id: row.id,
    foodId: row.foodId,
    foodName: row.foodName,
    servingName: row.servingName,
    servings: row.servings,
    meal: row.meal,
    eatenAt: row.eatenAt,
    nutrients: Nutrients(
      kcal: row.kcal,
      proteinG: row.proteinG,
      carbsG: row.carbsG,
      fatG: row.fatG,
    ),
  );
}
