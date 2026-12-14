import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../utils/id_generator.dart';
import 'enums.dart';
import 'seed/default_exercises.dart';
import 'tables/exercise_sets_table.dart';
import 'tables/exercises_table.dart';
import 'tables/workout_exercises_table.dart';
import 'tables/workouts_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Exercises, Workouts, WorkoutExercises, ExerciseSets])
class AppDatabase extends _$AppDatabase {
  /// [executor] lets tests pass an in-memory database.
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  /// Increase this number every time the schema changes, and add the
  /// matching step in [migration].
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await seedDefaultExercises(this);
    },
    beforeOpen: (details) async {
      // SQLite does not enforce foreign keys unless asked to.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static QueryExecutor _openConnection() => driftDatabase(name: 'gym_app');
}
