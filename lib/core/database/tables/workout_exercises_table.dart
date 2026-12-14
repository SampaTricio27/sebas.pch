import 'package:drift/drift.dart';

import 'exercises_table.dart';
import 'sync_columns.dart';
import 'workouts_table.dart';

/// An exercise performed inside a specific workout (join table).
/// The same exercise can appear in many workouts, each with its own sets.
@TableIndex(name: 'idx_workout_exercises_workout', columns: {#workoutId})
@TableIndex(name: 'idx_workout_exercises_exercise', columns: {#exerciseId})
class WorkoutExercises extends Table with SyncColumns {
  TextColumn get workoutId =>
      text().references(Workouts, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId =>
      text().references(Exercises, #id, onDelete: KeyAction.restrict)();
  IntColumn get orderIndex => integer()();
  TextColumn get notes => text().nullable()();
}
