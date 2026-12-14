import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/app_database.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/core/database/seed/default_exercises.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  test('seeds the default exercises on creation', () async {
    final exercises = await db.select(db.exercises).get();
    expect(exercises, isNotEmpty);
    expect(exercises.every((e) => !e.isCustom), isTrue);

    final bench = await (db.select(
      db.exercises,
    )..where((e) => e.id.equals(defaultExerciseId('bench_press')))).getSingle();
    expect(bench.name, 'Press de banca');
    expect(bench.muscleGroup, MuscleGroup.chest);
  });

  test('seeded ids are the same on every install', () {
    expect(defaultExerciseId('squat'), defaultExerciseId('squat'));
    expect(defaultExerciseId('squat'), isNot(defaultExerciseId('deadlift')));
  });

  test('stores a full workout: workout -> exercise -> sets', () async {
    final workout = await db
        .into(db.workouts)
        .insertReturning(
          WorkoutsCompanion.insert(
            name: const Value('Día de pierna'),
            startedAt: DateTime.utc(2026, 12, 14, 18),
          ),
        );
    expect(workout.id, hasLength(36)); // generated UUID

    final workoutExercise = await db
        .into(db.workoutExercises)
        .insertReturning(
          WorkoutExercisesCompanion.insert(
            workoutId: workout.id,
            exerciseId: defaultExerciseId('squat'),
            orderIndex: 0,
          ),
        );

    for (var i = 1; i <= 3; i++) {
      await db
          .into(db.exerciseSets)
          .insert(
            ExerciseSetsCompanion.insert(
              workoutExerciseId: workoutExercise.id,
              setNumber: i,
              reps: 10,
              weightKg: const Value(60),
            ),
          );
    }

    final sets = await db.select(db.exerciseSets).get();
    expect(sets, hasLength(3));
    expect(sets.first.weightKg, 60);
    expect(sets.first.deletedAt, isNull);
  });

  test('rejects a set that points to a missing exercise entry', () async {
    expect(
      () => db
          .into(db.exerciseSets)
          .insert(
            ExerciseSetsCompanion.insert(
              workoutExerciseId: 'does-not-exist',
              setNumber: 1,
              reps: 10,
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('rejects negative reps or weight', () async {
    final workout = await db
        .into(db.workouts)
        .insertReturning(
          WorkoutsCompanion.insert(startedAt: DateTime.now().toUtc()),
        );
    final we = await db
        .into(db.workoutExercises)
        .insertReturning(
          WorkoutExercisesCompanion.insert(
            workoutId: workout.id,
            exerciseId: defaultExerciseId('push_up'),
            orderIndex: 0,
          ),
        );
    expect(
      () => db
          .into(db.exerciseSets)
          .insert(
            ExerciseSetsCompanion.insert(
              workoutExerciseId: we.id,
              setNumber: 1,
              reps: -5,
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });
}
