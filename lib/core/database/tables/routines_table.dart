// Drift's check() constraints reference the column itself; this is expected.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import 'exercises_table.dart';
import 'sync_columns.dart';

/// A training plan. Only one routine is active at a time.
class Routines extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1, max: 100)();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}

/// One day of a routine ("Tren superior A").
@TableIndex(name: 'idx_routine_days_routine', columns: {#routineId})
class RoutineDays extends Table with SyncColumns {
  TextColumn get routineId =>
      text().references(Routines, #id, onDelete: KeyAction.cascade)();
  IntColumn get dayIndex => integer()();
  TextColumn get name => text()();
}

/// An exercise planned for a routine day, with its target.
@TableIndex(name: 'idx_routine_day_exercises_day', columns: {#routineDayId})
class RoutineDayExercises extends Table with SyncColumns {
  TextColumn get routineDayId =>
      text().references(RoutineDays, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId =>
      text().references(Exercises, #id, onDelete: KeyAction.restrict)();
  IntColumn get orderIndex => integer()();
  IntColumn get sets => integer().check(sets.isBiggerOrEqualValue(1))();
  IntColumn get repsMin => integer()();
  IntColumn get repsMax => integer()();
  IntColumn get restSeconds => integer()();
}
