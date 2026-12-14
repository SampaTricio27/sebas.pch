import 'dart:async';

import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/features/food/data/food_repository.dart';
import 'package:gym_app/features/food/domain/food_item.dart';
import 'package:gym_app/features/food/domain/nutrients.dart';

/// In-memory stand-in for [FoodRepository]. Every stream re-reads the list
/// whenever something changes.
class FakeFoodRepository implements FoodRepository {
  FakeFoodRepository({List<DiaryEntry>? entries, List<FoodItem>? customFoods})
    : entries = [...?entries],
      customFoods = [...?customFoods];

  final List<DiaryEntry> entries;
  final List<FoodItem> customFoods;
  final _changes = StreamController<void>.broadcast();
  var _nextId = 0;

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  @override
  Stream<List<FoodItem>> watchCustomFoods() => _watch(() => [...customFoods]);

  @override
  Future<FoodItem> createCustomFood({
    required String name,
    required String servingName,
    double? servingGrams,
    required Nutrients perServing,
  }) async {
    final food = FoodItem(
      id: 'custom${_nextId++}',
      name: name.trim(),
      category: FoodCategory.other,
      servingName: servingName.trim(),
      servingGrams: servingGrams,
      perServing: perServing,
      isCustom: true,
    );
    customFoods.add(food);
    _changes.add(null);
    return food;
  }

  @override
  Stream<List<DiaryEntry>> watchDay(DateTime localDay) => _watch(
    () => [
      for (final e in entries)
        if (_sameDay(e.eatenAt.toLocal(), localDay)) e,
    ],
  );

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Future<String> logFood(
    FoodItem food, {
    required double servings,
    required Meal meal,
    DateTime? eatenAt,
  }) async {
    final id = 'entry${_nextId++}';
    entries.add(
      DiaryEntry(
        id: id,
        foodId: food.id,
        foodName: food.name,
        servingName: food.servingName,
        servings: servings,
        meal: meal,
        eatenAt: (eatenAt ?? DateTime.now()).toUtc(),
        nutrients: food.nutrientsFor(servings),
      ),
    );
    _changes.add(null);
    return id;
  }

  @override
  Future<void> updateEntry(
    String id, {
    required double servings,
    required Meal meal,
  }) async {
    final i = entries.indexWhere((e) => e.id == id);
    final old = entries[i];
    entries[i] = DiaryEntry(
      id: old.id,
      foodId: old.foodId,
      foodName: old.foodName,
      servingName: old.servingName,
      servings: servings,
      meal: meal,
      eatenAt: old.eatenAt,
      nutrients: old.nutrients * (servings / old.servings),
    );
    _changes.add(null);
  }

  @override
  Future<void> deleteEntry(String id) async {
    entries.removeWhere((e) => e.id == id);
    _changes.add(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
