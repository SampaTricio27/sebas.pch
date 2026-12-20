import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/app_database.dart';
import 'package:gym_app/core/database/seed/default_exercises.dart';
import 'package:gym_app/features/analysis/domain/workout_analysis.dart';
import 'package:gym_app/features/progress/domain/progress.dart';
import 'package:gym_app/features/workouts/data/workout_models.dart';
import 'package:gym_app/features/workouts/data/workout_repository.dart';

/// Real database + real rules: checks the SQL and the analysis together.
void main() {
  late AppDatabase db;
  late WorkoutRepository repo;
  late DateTime now;

  final bench = defaultExerciseId('bench_press');
  final pushUp = defaultExerciseId('push_up');
  final treadmill = defaultExerciseId('treadmill');

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 1, 18);
    repo = WorkoutRepository(db, clock: () => now);
  });

  tearDown(() => db.close());

  /// Logs a finished workout one day after the previous one.
  /// [sets]: exercise id → list of (kg, reps).
  Future<String> workout(
    Map<String, List<(double, int)>> sets, {
    List<PlannedWorkoutExercise> planned = const [],
    bool finish = true,
  }) async {
    now = now.add(const Duration(days: 1));
    final w = await repo.startWorkout(exercises: planned);
    final existing = (await repo.watchActiveWorkout().first)!.exercises;
    for (final MapEntry(key: exerciseId, value: list) in sets.entries) {
      final entryId =
          existing
              .where((e) => e.exercise.id == exerciseId)
              .firstOrNull
              ?.entry
              .id ??
          (await repo.addExercise(workoutId: w.id, exerciseId: exerciseId)).id;
      for (final (kg, reps) in list) {
        await repo.addSet(workoutExerciseId: entryId, reps: reps, weightKg: kg);
      }
    }
    if (finish) await repo.finishWorkout(w.id);
    return w.id;
  }

  Future<List<Insight>> insightsOf(String workoutId, String exerciseId) async {
    final detail = (await repo.watchWorkout(workoutId).first)!;
    final previous = await repo.watchPreviousSets(workoutId).first;
    return analyzeWorkout(detail, previous).exercises
        .firstWhere((e) => e.exercise.exercise.id == exerciseId)
        .insights;
  }

  test('first time, then a record, then worse than last time', () async {
    final w1 = await workout({
      bench: [(60, 8)],
    });
    expect(await insightsOf(w1, bench), [isA<FirstTime>()]);

    final w2 = await workout({
      bench: [(62.5, 8), (60, 8)],
    });
    final record = (await insightsOf(w2, bench)).single as NewRecord;
    expect(record.best.weightKg, 62.5);
    expect(record.metric, ProgressMetric.weight);

    final w3 = await workout({
      bench: [(60, 8)],
    });
    final compared = (await insightsOf(w3, bench)).single as ComparedToLast;
    expect(compared.delta, -2.5);
    expect(compared.trend, -1);

    // An old workout is compared only with what came BEFORE it.
    expect(await insightsOf(w2, bench), [isA<NewRecord>()]);
  });

  test('same weight with more reps is better', () async {
    await workout({
      bench: [(60, 8)],
    });
    await workout({
      bench: [(70, 3)],
    });
    final w = await workout({
      bench: [(70, 5)],
    });
    // 70 × 5 beats the record 70 × 3.
    expect(await insightsOf(w, bench), [isA<NewRecord>()]);

    final w2 = await workout({
      bench: [(60, 10)],
    });
    final c = (await insightsOf(w2, bench)).single as ComparedToLast;
    expect((c.last.weightKg, c.last.reps), (70, 5));
    expect(c.trend, -1);
  });

  test('all sets at the top of the range: go heavier', () async {
    await workout({
      bench: [(65, 6)],
    });
    await workout({
      bench: [(60, 10)],
    });
    final w = await workout({
      bench: [(60, 12), (60, 12), (60, 12)],
    });
    final insights = await insightsOf(w, bench);
    expect(insights.first, isA<ComparedToLast>());
    expect((insights.first as ComparedToLast).trend, 1);
    final up = insights.last as IncreaseWeight;
    expect((up.reps, up.weightKg), (12, 60));
  });

  test('uses the routine target and warns about missing sets', () async {
    final w = await workout(
      {
        bench: [(50, 8), (50, 8)],
      },
      planned: [
        PlannedWorkoutExercise(
          exerciseId: bench,
          targetSets: 3,
          targetRepsMin: 6,
          targetRepsMax: 8,
        ),
      ],
    );
    final insights = await insightsOf(w, bench);
    expect(insights.first, isA<FirstTime>());
    final missed = insights.whereType<MissedSets>().single;
    expect((missed.done, missed.target), (2, 3));
    // 8 reps is the top of 6–8, but a set is missing: no suggestion yet.
    expect(insights.whereType<IncreaseWeight>(), isEmpty);
  });

  test('bodyweight exercise: make it harder', () async {
    final w = await workout({
      pushUp: [(0, 15), (0, 12)],
    });
    final insights = await insightsOf(w, pushUp);
    expect(insights.last, isA<MakeItHarder>());
  });

  test('cardio compares distance', () async {
    Future<String> run(double km) async {
      now = now.add(const Duration(days: 1));
      final w = await repo.startWorkout();
      final e = await repo.addExercise(workoutId: w.id, exerciseId: treadmill);
      await repo.addSet(
        workoutExerciseId: e.id,
        reps: 0,
        durationSeconds: 1200,
        distanceKm: km,
      );
      await repo.finishWorkout(w.id);
      return w.id;
    }

    await run(3);
    final w = await run(3.4);
    final record = (await insightsOf(w, treadmill)).single as NewRecord;
    expect(record.metric, ProgressMetric.distance);
    expect(record.best.distanceKm, 3.4);
  });

  test('unfinished and deleted workouts are not part of the history', () async {
    await workout({
      bench: [(100, 5)],
    }, finish: false);
    final active = (await repo.watchActiveWorkout().first)!.workout.id;
    await repo.discardWorkout(active);

    final w = await workout({
      bench: [(60, 8)],
    });
    expect(await insightsOf(w, bench), [isA<FirstTime>()]);
  });
}
