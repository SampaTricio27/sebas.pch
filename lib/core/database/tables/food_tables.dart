// Drift's check() constraints reference the column itself; this is expected.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../enums.dart';
import 'sync_columns.dart';

/// Foods created by the user. The Venezuelan catalog is NOT here: it lives
/// in code (`food_catalog.dart`) so its values can be corrected with an app
/// update, without a migration.
///
/// Values are per serving ("1 empanada de la esquina"), because that is how
/// people think about food; grams are optional.
class CustomFoods extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get servingName => text().withLength(min: 1, max: 60)();
  RealColumn get servingGrams =>
      real().nullable().check(servingGrams.isBiggerThanValue(0))();
  RealColumn get kcal => real().check(kcal.isBiggerOrEqualValue(0))();
  RealColumn get proteinG => real().check(proteinG.isBiggerOrEqualValue(0))();
  RealColumn get carbsG => real().check(carbsG.isBiggerOrEqualValue(0))();
  RealColumn get fatG => real().check(fatG.isBiggerOrEqualValue(0))();
}

/// What the user ate. It keeps a *copy* of the name and nutrients at the
/// moment of logging: correcting a food later does not rewrite past days,
/// and the diary needs no join. [foodId] points to the catalog or to
/// [CustomFoods], so it has no foreign key.
@TableIndex(name: 'idx_food_log_eaten_at', columns: {#eatenAt})
class FoodLogEntries extends Table with SyncColumns {
  TextColumn get foodId => text()();
  TextColumn get foodName => text()();
  TextColumn get servingName => text()();
  RealColumn get servings => real().check(servings.isBiggerThanValue(0))();
  TextColumn get meal => textEnum<Meal>()();
  DateTimeColumn get eatenAt => dateTime()();

  /// Totals for [servings] (not per serving).
  RealColumn get kcal => real()();
  RealColumn get proteinG => real()();
  RealColumn get carbsG => real()();
  RealColumn get fatG => real()();
}
