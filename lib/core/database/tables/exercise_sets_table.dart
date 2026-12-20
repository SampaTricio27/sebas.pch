// Drift's check() constraints reference the column itself; this is expected.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import 'sync_columns.dart';
import 'workout_exercises_table.dart';

/// A single set: reps x weight, or a duration (and distance) for timed and
/// cardio exercises (v5). Weight is always stored in kg (0 = bodyweight);
/// converting to lb is only a display concern. Distance is in km.
@TableIndex(
  name: 'idx_exercise_sets_workout_exercise',
  columns: {#workoutExerciseId},
)
class ExerciseSets extends Table with SyncColumns {
  TextColumn get workoutExerciseId =>
      text().references(WorkoutExercises, #id, onDelete: KeyAction.cascade)();
  IntColumn get setNumber =>
      integer().check(setNumber.isBiggerOrEqualValue(1))();
  IntColumn get reps => integer().check(reps.isBiggerOrEqualValue(0))();
  RealColumn get weightKg => real()
      .withDefault(const Constant(0.0))
      .check(weightKg.isBiggerOrEqualValue(0))();
  BoolColumn get isWarmup => boolean().withDefault(const Constant(false))();
  IntColumn get durationSeconds =>
      integer().nullable().check(durationSeconds.isBiggerOrEqualValue(0))();
  RealColumn get distanceKm =>
      real().nullable().check(distanceKm.isBiggerOrEqualValue(0))();
}
