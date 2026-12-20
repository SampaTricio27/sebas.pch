import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../utils/id_generator.dart';
import 'enums.dart';
import 'seed/default_exercises.dart';
import 'app_database.steps.dart';
import 'tables/app_settings_table.dart';
import 'tables/body_weight_entries_table.dart';
import 'tables/exercise_sets_table.dart';
import 'tables/exercises_table.dart';
import 'tables/food_tables.dart';
import 'tables/routines_table.dart';
import 'tables/workout_exercises_table.dart';
import 'tables/user_profiles_table.dart';
import 'tables/workouts_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Exercises,
    Workouts,
    WorkoutExercises,
    ExerciseSets,
    UserProfiles,
    BodyWeightEntries,
    Routines,
    RoutineDays,
    RoutineDayExercises,
    CustomFoods,
    FoodLogEntries,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// [executor] lets tests pass an in-memory database.
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  /// Increase this number every time the schema changes, then run
  /// `dart run drift_dev make-migrations` and write the new step in
  /// [migration]. Never edit an old step: phones may still need it.
  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await seedDefaultExercises(this);
    },
    // Runs on phones that already have an older version installed.
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        await m.createTable(schema.userProfiles);
        await m.createTable(schema.bodyWeightEntries);
        await m.createIndex(schema.idxBodyWeightMeasuredAt);
      },
      from2To3: (m, schema) async {
        await m.createTable(schema.routines);
        await m.createTable(schema.routineDays);
        await m.createTable(schema.routineDayExercises);
        await m.createIndex(schema.idxRoutineDaysRoutine);
        await m.createIndex(schema.idxRoutineDayExercisesDay);
        await m.addColumn(schema.workouts, schema.workouts.routineDayId);
        await m.addColumn(
          schema.workoutExercises,
          schema.workoutExercises.targetSets,
        );
        await m.addColumn(
          schema.workoutExercises,
          schema.workoutExercises.targetRepsMin,
        );
        await m.addColumn(
          schema.workoutExercises,
          schema.workoutExercises.targetRepsMax,
        );
      },
      from3To4: (m, schema) async {
        await m.createTable(schema.customFoods);
        await m.createTable(schema.foodLogEntries);
        await m.createIndex(schema.idxFoodLogEatenAt);
      },
      from4To5: (m, schema) async {
        await m.createTable(schema.appSettings);
        await m.addColumn(schema.exercises, schema.exercises.tracking);
        await m.addColumn(
          schema.exerciseSets,
          schema.exerciseSets.durationSeconds,
        );
        await m.addColumn(schema.exerciseSets, schema.exerciseSets.distanceKm);
        await seedExercisesV5(m.database);
      },
    ),
    beforeOpen: (details) async {
      // SQLite does not enforce foreign keys unless asked to.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// On the phone: a SQLite file. On the web: SQLite compiled to
  /// WebAssembly (`web/sqlite3.wasm`), run by `web/drift_worker.js`, saved in
  /// the browser's storage (OPFS or IndexedDB, whichever the browser has).
  static QueryExecutor _openConnection() => driftDatabase(
    name: 'gym_app',
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );
}
