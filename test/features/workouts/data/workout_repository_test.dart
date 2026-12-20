import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/app_database.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/core/database/seed/default_exercises.dart';
import 'package:gym_app/features/workouts/data/workout_repository.dart';

void main() {
  late AppDatabase db;
  late WorkoutRepository repo;
  late DateTime now;

  final squat = defaultExerciseId('squat');
  final benchPress = defaultExerciseId('bench_press');

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 14, 18);
    repo = WorkoutRepository(db, clock: () => now);
  });

  tearDown(() => db.close());

  /// Moves the fake clock forward so `updatedAt` changes are visible.
  void advance([Duration by = const Duration(minutes: 1)]) {
    now = now.add(by);
  }

  group('startWorkout', () {
    test('creates a workout in progress', () async {
      final workout = await repo.startWorkout(name: 'Día de pierna');

      expect(workout.name, 'Día de pierna');
      expect(workout.startedAt, now);
      expect(workout.endedAt, isNull);
    });

    test(
      'resumes the workout in progress instead of creating another',
      () async {
        final first = await repo.startWorkout();
        advance();
        final second = await repo.startWorkout();

        expect(second.id, first.id);
        expect(await db.select(db.workouts).get(), hasLength(1));
      },
    );

    test('creates a new one after the previous was finished', () async {
      final first = await repo.startWorkout();
      await repo.finishWorkout(first.id);
      advance();
      final second = await repo.startWorkout();

      expect(second.id, isNot(first.id));
    });
  });

  group('exercises', () {
    test('are added in order', () async {
      final workout = await repo.startWorkout();
      await repo.addExercise(workoutId: workout.id, exerciseId: squat);
      await repo.addExercise(workoutId: workout.id, exerciseId: benchPress);

      final detail = await repo.watchActiveWorkout().first;
      expect(detail!.exercises.map((e) => e.exercise.name), [
        'Sentadilla con barra',
        'Press de banca',
      ]);
      expect(detail.exercises.map((e) => e.entry.orderIndex), [0, 1]);
    });

    test('removing one also removes its sets (soft delete)', () async {
      final workout = await repo.startWorkout();
      final entry = await repo.addExercise(
        workoutId: workout.id,
        exerciseId: squat,
      );
      await repo.addSet(workoutExerciseId: entry.id, reps: 10, weightKg: 60);

      await repo.removeExercise(entry.id);

      final detail = await repo.watchActiveWorkout().first;
      expect(detail!.exercises, isEmpty);
      // Rows still exist (for sync) but are marked as deleted.
      final sets = await db.select(db.exerciseSets).get();
      expect(sets.single.deletedAt, isNotNull);
    });
  });

  group('sets', () {
    late String entryId;

    setUp(() async {
      final workout = await repo.startWorkout();
      final entry = await repo.addExercise(
        workoutId: workout.id,
        exerciseId: squat,
      );
      entryId = entry.id;
    });

    Future<List<ExerciseSet>> currentSets() async {
      final detail = await repo.watchActiveWorkout().first;
      return detail!.exercises.single.sets;
    }

    test('are numbered 1, 2, 3', () async {
      await repo.addSet(workoutExerciseId: entryId, reps: 12, weightKg: 40);
      await repo.addSet(workoutExerciseId: entryId, reps: 10, weightKg: 50);
      await repo.addSet(workoutExerciseId: entryId, reps: 8, weightKg: 60);

      final sets = await currentSets();
      expect(sets.map((s) => s.setNumber), [1, 2, 3]);
      expect(sets.map((s) => s.weightKg), [40, 50, 60]);
    });

    test('cardio sets keep duration and distance', () async {
      final set = await repo.addSet(
        workoutExerciseId: entryId,
        reps: 0,
        durationSeconds: 1200,
        distanceKm: 3.2,
      );
      expect(set.durationSeconds, 1200);
      expect(set.distanceKm, 3.2);

      await repo.updateSet(
        set.id,
        durationSeconds: const Value(1500),
        distanceKm: const Value(null),
      );
      final updated = (await currentSets()).single;
      expect(updated.durationSeconds, 1500);
      expect(updated.distanceKm, isNull);

      expect(
        () => repo.addSet(
          workoutExerciseId: entryId,
          reps: 0,
          durationSeconds: -1,
        ),
        throwsArgumentError,
      );
    });

    test('weight defaults to 0 (bodyweight)', () async {
      final set = await repo.addSet(workoutExerciseId: entryId, reps: 15);
      expect(set.weightKg, 0);
    });

    test('update changes only the given values and updatedAt', () async {
      final set = await repo.addSet(
        workoutExerciseId: entryId,
        reps: 10,
        weightKg: 50,
      );
      advance();

      await repo.updateSet(set.id, weightKg: 55);

      final updated = (await currentSets()).single;
      expect(updated.reps, 10);
      expect(updated.weightKg, 55);
      expect(updated.updatedAt, now);
      expect(updated.createdAt, isNot(now));
    });

    test('deleting one renumbers the rest without gaps', () async {
      await repo.addSet(workoutExerciseId: entryId, reps: 12);
      final middle = await repo.addSet(workoutExerciseId: entryId, reps: 10);
      await repo.addSet(workoutExerciseId: entryId, reps: 8);

      await repo.deleteSet(middle.id);

      final sets = await currentSets();
      expect(sets.map((s) => s.setNumber), [1, 2]);
      expect(sets.map((s) => s.reps), [12, 8]);

      // A new set continues after the last one.
      await repo.addSet(workoutExerciseId: entryId, reps: 6);
      expect((await currentSets()).map((s) => s.setNumber), [1, 2, 3]);
    });

    test('negative reps or weight are rejected', () {
      expect(
        () => repo.addSet(workoutExerciseId: entryId, reps: -1),
        throwsArgumentError,
      );
      expect(
        () => repo.addSet(workoutExerciseId: entryId, reps: 5, weightKg: -10),
        throwsArgumentError,
      );
    });
  });

  group('finish and discard', () {
    test('finishing sets endedAt and there is no active workout', () async {
      final workout = await repo.startWorkout();
      advance(const Duration(hours: 1));

      await repo.finishWorkout(workout.id);

      expect(await repo.watchActiveWorkout().first, isNull);
      final finished = await repo.watchWorkout(workout.id).first;
      expect(finished!.workout.endedAt, now);
      expect(finished.isInProgress, isFalse);
    });

    test('discarding soft-deletes the workout and everything in it', () async {
      final workout = await repo.startWorkout();
      final entry = await repo.addExercise(
        workoutId: workout.id,
        exerciseId: squat,
      );
      await repo.addSet(workoutExerciseId: entry.id, reps: 10);

      await repo.discardWorkout(workout.id);

      expect(await repo.watchActiveWorkout().first, isNull);
      expect(await repo.watchWorkout(workout.id).first, isNull);
      final allSets = await db.select(db.exerciseSets).get();
      expect(allSets.every((s) => s.deletedAt != null), isTrue);
    });
  });

  test('watchActiveWorkout emits again on every change', () async {
    final workout = await repo.startWorkout();
    final emissions = <int>[]; // number of sets seen in each emission

    final subscription = repo.watchActiveWorkout().listen((detail) {
      emissions.add(
        detail!.exercises.fold(0, (total, e) => total + e.sets.length),
      );
    });

    await pumpEventQueue();
    final entry = await repo.addExercise(
      workoutId: workout.id,
      exerciseId: squat,
    );
    await pumpEventQueue();
    await repo.addSet(workoutExerciseId: entry.id, reps: 10);
    await pumpEventQueue();
    await repo.addSet(workoutExerciseId: entry.id, reps: 8);
    await pumpEventQueue();
    await subscription.cancel();

    expect(emissions, [0, 0, 1, 2]);
  });

  group('watchHistory', () {
    test('lists only finished workouts, newest first, with totals', () async {
      // Older workout: 2 working sets + 1 warm-up of squat.
      final older = await repo.startWorkout(name: 'Pierna');
      final squatEntry = await repo.addExercise(
        workoutId: older.id,
        exerciseId: squat,
      );
      await repo.addSet(
        workoutExerciseId: squatEntry.id,
        reps: 10,
        weightKg: 20,
        isWarmup: true,
      );
      await repo.addSet(
        workoutExerciseId: squatEntry.id,
        reps: 10,
        weightKg: 60,
      );
      await repo.addSet(
        workoutExerciseId: squatEntry.id,
        reps: 8,
        weightKg: 70,
      );
      advance(const Duration(minutes: 50));
      await repo.finishWorkout(older.id);

      // Newer workout with no exercises.
      advance(const Duration(days: 1));
      final newer = await repo.startWorkout();
      advance(const Duration(minutes: 30));
      await repo.finishWorkout(newer.id);

      // One in progress: must not appear.
      advance(const Duration(days: 1));
      await repo.startWorkout();

      final history = await repo.watchHistory().first;
      expect(history.map((w) => w.id), [newer.id, older.id]);

      final pierna = history.last;
      expect(pierna.name, 'Pierna');
      expect(pierna.exerciseCount, 1);
      expect(pierna.setCount, 3);
      expect(pierna.volumeKg, 10 * 60 + 8 * 70); // warm-up excluded
      expect(pierna.duration, const Duration(minutes: 50));
      expect(pierna.startedAt.isUtc, isTrue);

      expect(history.first.setCount, 0);
      expect(history.first.volumeKg, 0);
    });

    test('deleted sets and discarded workouts are not counted', () async {
      final workout = await repo.startWorkout();
      final entry = await repo.addExercise(
        workoutId: workout.id,
        exerciseId: benchPress,
      );
      final set = await repo.addSet(
        workoutExerciseId: entry.id,
        reps: 5,
        weightKg: 100,
      );
      await repo.addSet(workoutExerciseId: entry.id, reps: 5, weightKg: 80);
      await repo.deleteSet(set.id);
      await repo.finishWorkout(workout.id);

      final discarded = await repo.startWorkout();
      await repo.finishWorkout(discarded.id);
      await repo.discardWorkout(discarded.id);

      final history = await repo.watchHistory().first;
      expect(history.single.setCount, 1);
      expect(history.single.volumeKg, 400);
    });
  });

  group('progress', () {
    /// A finished workout with one exercise and the given (kg, reps) sets.
    Future<void> session(
      String exerciseId,
      List<(double, int)> sets, {
      bool finish = true,
      bool warmupFirst = false,
    }) async {
      final workout = await repo.startWorkout();
      final entry = await repo.addExercise(
        workoutId: workout.id,
        exerciseId: exerciseId,
      );
      if (warmupFirst) {
        await repo.addSet(
          workoutExerciseId: entry.id,
          reps: 10,
          weightKg: 200,
          isWarmup: true,
        );
      }
      for (final (kg, reps) in sets) {
        await repo.addSet(
          workoutExerciseId: entry.id,
          reps: reps,
          weightKg: kg,
        );
      }
      if (finish) await repo.finishWorkout(workout.id);
      advance(const Duration(days: 2));
    }

    test('trained exercises, most trained first', () async {
      await session(benchPress, [(60, 8)]);
      await session(squat, [(80, 5)]);
      await session(squat, [(85, 5)]);

      final trained = await repo.watchTrainedExercises().first;
      expect(trained.map((e) => e.id), [squat, benchPress]);
      expect(trained.first.sessionCount, 2);
      expect(trained.first.name, 'Sentadilla con barra');
    });

    test('sets of an exercise skip warm-ups and unfinished workouts', () async {
      await session(squat, [(80, 5), (82.5, 3)], warmupFirst: true);
      await session(benchPress, [(60, 8)]);
      await session(squat, [(100, 1)], finish: false);

      final sets = await repo.watchExerciseSets(squat).first;
      expect(sets.map((s) => s.weightKg), [80, 82.5]);
      expect(sets.first.startedAt.isUtc, isTrue);
    });

    test('cardio sets carry duration, distance and tracking', () async {
      final treadmill = defaultExerciseId('treadmill');
      final workout = await repo.startWorkout();
      final entry = await repo.addExercise(
        workoutId: workout.id,
        exerciseId: treadmill,
      );
      await repo.addSet(
        workoutExerciseId: entry.id,
        reps: 0,
        durationSeconds: 1800,
        distanceKm: 4,
      );
      await repo.finishWorkout(workout.id);

      final trained = await repo.watchTrainedExercises().first;
      expect(trained.single.tracking, ExerciseTracking.cardio);
      final sets = await repo.watchExerciseSets(treadmill).first;
      expect(sets.single.durationSeconds, 1800);
      expect(sets.single.distanceKm, 4);
    });

    test('a discarded workout disappears from progress', () async {
      final workout = await repo.startWorkout();
      final entry = await repo.addExercise(
        workoutId: workout.id,
        exerciseId: squat,
      );
      await repo.addSet(workoutExerciseId: entry.id, reps: 5, weightKg: 80);
      await repo.finishWorkout(workout.id);
      await repo.discardWorkout(workout.id);

      expect(await repo.watchTrainedExercises().first, isEmpty);
      expect(await repo.watchExerciseSets(squat).first, isEmpty);
    });
  });
}
