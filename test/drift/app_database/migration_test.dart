// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:gym_app/core/database/app_database.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/core/database/seed/default_exercises.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  // Users already have workouts on their phones: updating the app must
  // never lose them.
  test('migration from v1 to v2 keeps existing workouts', () async {
    // Schema snapshots see the raw stored value: ISO-8601 text.
    const date = '2026-12-01T18:00:00.000Z';
    const end = '2026-12-01T19:00:00.000Z';
    final oldWorkouts = [
      v1.WorkoutsData(
        id: 'w1',
        createdAt: date,
        updatedAt: date,
        name: 'Pierna',
        startedAt: date,
        endedAt: end,
      ),
    ];
    final expectedWorkouts = [
      v2.WorkoutsData(
        id: 'w1',
        createdAt: date,
        updatedAt: date,
        name: 'Pierna',
        startedAt: date,
        endedAt: end,
      ),
    ];

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.workouts, oldWorkouts);
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.workouts).get(), expectedWorkouts);
        expect(await newDb.select(newDb.userProfiles).get(), isEmpty);
      },
    );
  });

  test('migration from v2 to v3 keeps workouts and their exercises', () async {
    const date = '2026-12-01T18:00:00.000Z';
    // A custom exercise, so the test does not depend on the seed.
    const oldExercise = v2.ExercisesData(
      id: 'e1',
      createdAt: date,
      updatedAt: date,
      name: 'Remo en TRX',
      muscleGroup: 'back',
      equipment: 'other',
      isCustom: 1,
    );
    const oldWorkout = v2.WorkoutsData(
      id: 'w1',
      createdAt: date,
      updatedAt: date,
      startedAt: date,
    );
    const oldEntry = v2.WorkoutExercisesData(
      id: 'we1',
      createdAt: date,
      updatedAt: date,
      workoutId: 'w1',
      exerciseId: 'e1',
      orderIndex: 0,
    );

    await verifier.testWithDataIntegrity(
      oldVersion: 2,
      newVersion: 3,
      createOld: v2.DatabaseAtV2.new,
      createNew: v3.DatabaseAtV3.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(oldDb.exercises, oldExercise);
        batch.insert(oldDb.workouts, oldWorkout);
        batch.insert(oldDb.workoutExercises, oldEntry);
      },
      validateItems: (newDb) async {
        final workout = await newDb.select(newDb.workouts).getSingle();
        expect(workout.id, 'w1');
        expect(workout.routineDayId, isNull);

        final entry = await newDb.select(newDb.workoutExercises).getSingle();
        expect(entry.id, 'we1');
        expect(entry.targetSets, isNull);
        expect(await newDb.select(newDb.routines).get(), isEmpty);
      },
    );
  });

  test(
    'migration from v3 to v4 keeps routines and adds empty food diary',
    () async {
      const date = '2026-12-01T18:00:00.000Z';
      const oldRoutine = v3.RoutinesData(
        id: 'r1',
        createdAt: date,
        updatedAt: date,
        name: 'Mi rutina',
        isActive: 1,
      );

      await verifier.testWithDataIntegrity(
        oldVersion: 3,
        newVersion: 4,
        createOld: v3.DatabaseAtV3.new,
        createNew: v4.DatabaseAtV4.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insert(oldDb.routines, oldRoutine);
        },
        validateItems: (newDb) async {
          final routine = await newDb.select(newDb.routines).getSingle();
          expect(routine.name, 'Mi rutina');
          expect(await newDb.select(newDb.customFoods).get(), isEmpty);
          expect(await newDb.select(newDb.foodLogEntries).get(), isEmpty);
        },
      );
    },
  );

  test('migration from v4 to v5 adds cardio and keeps sets', () async {
    const date = '2026-12-01T18:00:00.000Z';
    final plankId = defaultExerciseId('plank');
    final oldPlank = v4.ExercisesData(
      id: plankId,
      createdAt: date,
      updatedAt: date,
      name: 'Plancha',
      muscleGroup: 'abs',
      equipment: 'bodyweight',
      isCustom: 0,
    );
    const oldWorkout = v4.WorkoutsData(
      id: 'w1',
      createdAt: date,
      updatedAt: date,
      startedAt: date,
      endedAt: date,
    );
    final oldEntry = v4.WorkoutExercisesData(
      id: 'we1',
      createdAt: date,
      updatedAt: date,
      workoutId: 'w1',
      exerciseId: plankId,
      orderIndex: 0,
    );
    const oldSet = v4.ExerciseSetsData(
      id: 's1',
      createdAt: date,
      updatedAt: date,
      workoutExerciseId: 'we1',
      setNumber: 1,
      reps: 1,
      weightKg: 0,
      isWarmup: 0,
    );

    await verifier.testWithDataIntegrity(
      oldVersion: 4,
      newVersion: 5,
      createOld: v4.DatabaseAtV4.new,
      createNew: v5.DatabaseAtV5.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(oldDb.exercises, oldPlank);
        batch.insert(oldDb.workouts, oldWorkout);
        batch.insert(oldDb.workoutExercises, oldEntry);
        batch.insert(oldDb.exerciseSets, oldSet);
      },
      validateItems: (newDb) async {
        final exercises = await newDb.select(newDb.exercises).get();
        final plank = exercises.singleWhere((e) => e.id == plankId);
        expect(plank.tracking, 'time');
        final treadmill = exercises.singleWhere(
          (e) => e.id == defaultExerciseId('treadmill'),
        );
        expect(treadmill.name, 'Caminadora');
        expect(treadmill.tracking, 'cardio');
        // Every seeded exercise exists after updating.
        expect(exercises, hasLength(defaultExerciseKeys.length));

        final set = await newDb.select(newDb.exerciseSets).getSingle();
        expect(set.reps, 1);
        expect(set.durationSeconds, isNull);
        expect(await newDb.select(newDb.appSettings).get(), isEmpty);
      },
    );
  });

  test('a fresh install marks timed and cardio exercises', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final rows = await db.select(db.exercises).get();
    String trackingOf(String key) =>
        rows.singleWhere((e) => e.id == defaultExerciseId(key)).tracking.name;
    expect(trackingOf('plank'), ExerciseTracking.time.name);
    expect(trackingOf('treadmill'), ExerciseTracking.cardio.name);
    expect(trackingOf('bench_press'), ExerciseTracking.weightReps.name);
    await db.close();
  });
}
