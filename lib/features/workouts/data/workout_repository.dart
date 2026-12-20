import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../progress/domain/progress.dart';
import 'workout_models.dart';

final workoutRepositoryProvider = Provider<WorkoutRepository>(
  (ref) => WorkoutRepository(ref.watch(appDatabaseProvider)),
);

/// All reads and writes of workouts, their exercises and their sets.
///
/// Rules applied everywhere:
/// - Every write updates `updatedAt` (needed by the future sync).
/// - Nothing is deleted for real: we set `deletedAt` (soft delete),
///   and every read ignores rows where `deletedAt` is not null.
/// - Writes that touch several rows run inside a transaction, so a power
///   cut in the middle never leaves half-saved data.
class WorkoutRepository {
  WorkoutRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;

  /// Injected so tests can control the time.
  final DateTime Function() _clock;

  DateTime _now() => _clock().toUtc();

  // ---------------------------------------------------------------------------
  // Workouts
  // ---------------------------------------------------------------------------

  /// Starts a new workout, or returns the one already in progress.
  ///
  /// Only one workout can be in progress at a time. If the app was closed
  /// (or the phone died) mid-workout, starting again resumes it (and
  /// [exercises] are ignored).
  ///
  /// From a routine: pass [routineDayId] and the planned [exercises]; they
  /// are added with their targets so the user only logs the sets.
  Future<Workout> startWorkout({
    String? name,
    String? routineDayId,
    List<PlannedWorkoutExercise> exercises = const [],
  }) {
    return _db.transaction(() async {
      final active = await _activeWorkoutQuery().getSingleOrNull();
      if (active != null) return active;

      final now = _now();
      final workout = await _db
          .into(_db.workouts)
          .insertReturning(
            WorkoutsCompanion.insert(
              name: Value(name),
              startedAt: now,
              routineDayId: Value(routineDayId),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );

      await _db.batch((batch) {
        batch.insertAll(_db.workoutExercises, [
          for (final (order, e) in exercises.indexed)
            WorkoutExercisesCompanion.insert(
              workoutId: workout.id,
              exerciseId: e.exerciseId,
              orderIndex: order,
              targetSets: Value(e.targetSets),
              targetRepsMin: Value(e.targetRepsMin),
              targetRepsMax: Value(e.targetRepsMax),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
        ]);
      });
      return workout;
    });
  }

  /// The routine day of the most recent finished workout that came from a
  /// routine (null if none). Used to suggest the next day.
  Stream<String?> watchLastRoutineDayId() {
    return (_db.selectOnly(_db.workouts)
          ..addColumns([_db.workouts.routineDayId])
          ..where(
            _db.workouts.routineDayId.isNotNull() &
                _db.workouts.endedAt.isNotNull() &
                _db.workouts.deletedAt.isNull(),
          )
          ..orderBy([OrderingTerm.desc(_db.workouts.startedAt)])
          ..limit(1))
        .watchSingleOrNull()
        .map((row) => row?.read(_db.workouts.routineDayId));
  }

  /// Marks the workout as finished.
  Future<void> finishWorkout(String workoutId) async {
    final now = _now();
    await (_db.update(_db.workouts)..where((w) => w.id.equals(workoutId)))
        .write(WorkoutsCompanion(endedAt: Value(now), updatedAt: Value(now)));
  }

  /// Cancels a workout: soft-deletes it with all its exercises and sets.
  Future<void> discardWorkout(String workoutId) {
    return _db.transaction(() async {
      final now = _now();
      final entryIds = _db.selectOnly(_db.workoutExercises)
        ..addColumns([_db.workoutExercises.id])
        ..where(_db.workoutExercises.workoutId.equals(workoutId));

      await (_db.update(_db.exerciseSets)..where(
            (s) =>
                s.workoutExerciseId.isInQuery(entryIds) & s.deletedAt.isNull(),
          ))
          .write(_softDeleteSet(now));
      await (_db.update(
            _db.workoutExercises,
          )..where((e) => e.workoutId.equals(workoutId) & e.deletedAt.isNull()))
          .write(
            WorkoutExercisesCompanion(
              deletedAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      await (_db.update(
        _db.workouts,
      )..where((w) => w.id.equals(workoutId))).write(
        WorkoutsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
    });
  }

  /// Emits the workout in progress (or null) every time any of its data
  /// changes. The UI listens to this and redraws by itself.
  Stream<WorkoutDetail?> watchActiveWorkout() {
    return _watchDetail(_db.workouts.endedAt.isNull());
  }

  /// Emits one workout (finished or not) every time its data changes.
  Stream<WorkoutDetail?> watchWorkout(String workoutId) {
    return _watchDetail(_db.workouts.id.equals(workoutId));
  }

  /// All finished workouts, newest first, with their totals.
  ///
  /// Written in plain SQL: GROUP BY computes the totals of each workout in a
  /// single query. `readsFrom` tells Drift which tables to watch so the
  /// stream re-runs when any of them changes.
  Stream<List<WorkoutSummary>> watchHistory() {
    const sql = '''
      SELECT w.id, w.name, w.started_at, w.ended_at,
             COUNT(DISTINCT we.id) AS exercise_count,
             COUNT(s.id) AS set_count,
             COALESCE(SUM(CASE WHEN s.is_warmup = 0
                               THEN s.weight_kg * s.reps END), 0) AS volume_kg
      FROM workouts w
      LEFT JOIN workout_exercises we
             ON we.workout_id = w.id AND we.deleted_at IS NULL
      LEFT JOIN exercise_sets s
             ON s.workout_exercise_id = we.id AND s.deleted_at IS NULL
      WHERE w.deleted_at IS NULL AND w.ended_at IS NOT NULL
      GROUP BY w.id
      ORDER BY w.started_at DESC
    ''';
    return _db
        .customSelect(
          sql,
          readsFrom: {_db.workouts, _db.workoutExercises, _db.exerciseSets},
        )
        .watch()
        .map(
          (rows) => [
            for (final row in rows)
              WorkoutSummary(
                id: row.read<String>('id'),
                name: row.readNullable<String>('name'),
                startedAt: row.read<DateTime>('started_at'),
                endedAt: row.read<DateTime>('ended_at'),
                exerciseCount: row.read<int>('exercise_count'),
                setCount: row.read<int>('set_count'),
                volumeKg: row.read<double>('volume_kg'),
              ),
          ],
        );
  }

  /// Exercises with at least one working set in a finished workout,
  /// the most trained first.
  Stream<List<TrainedExercise>> watchTrainedExercises() {
    const sql = '''
      SELECT e.id, e.name, e.tracking, COUNT(DISTINCT w.id) AS session_count,
             MAX(w.started_at) AS last_at
      FROM exercise_sets s
      JOIN workout_exercises we ON we.id = s.workout_exercise_id
      JOIN workouts w ON w.id = we.workout_id
      JOIN exercises e ON e.id = we.exercise_id
      WHERE s.deleted_at IS NULL AND we.deleted_at IS NULL
        AND w.deleted_at IS NULL AND w.ended_at IS NOT NULL
        AND s.is_warmup = 0
      GROUP BY e.id
      ORDER BY session_count DESC, last_at DESC
    ''';
    return _db
        .customSelect(
          sql,
          readsFrom: {
            _db.exercises,
            _db.workouts,
            _db.workoutExercises,
            _db.exerciseSets,
          },
        )
        .watch()
        .map(
          (rows) => [
            for (final row in rows)
              TrainedExercise(
                id: row.read<String>('id'),
                name: row.read<String>('name'),
                sessionCount: row.read<int>('session_count'),
                tracking: _db.exercises.tracking.converter.fromSql(
                  row.read<String>('tracking'),
                ),
              ),
          ],
        );
  }

  /// Working sets (no warm-up) of one exercise in finished workouts.
  /// The progress logic picks the best set of each workout.
  Stream<List<SetRecord>> watchExerciseSets(String exerciseId) {
    const sql = '''
      SELECT w.id AS workout_id, w.started_at, s.weight_kg, s.reps,
             s.duration_seconds, s.distance_km
      FROM exercise_sets s
      JOIN workout_exercises we ON we.id = s.workout_exercise_id
      JOIN workouts w ON w.id = we.workout_id
      WHERE we.exercise_id = ?
        AND s.deleted_at IS NULL AND we.deleted_at IS NULL
        AND w.deleted_at IS NULL AND w.ended_at IS NOT NULL
        AND s.is_warmup = 0
      ORDER BY w.started_at
    ''';
    return _db
        .customSelect(
          sql,
          variables: [Variable.withString(exerciseId)],
          readsFrom: {_db.workouts, _db.workoutExercises, _db.exerciseSets},
        )
        .watch()
        .map(
          (rows) => [
            for (final row in rows)
              SetRecord(
                workoutId: row.read<String>('workout_id'),
                startedAt: row.read<DateTime>('started_at'),
                weightKg: row.read<double>('weight_kg'),
                reps: row.read<int>('reps'),
                durationSeconds: row.readNullable<int>('duration_seconds'),
                distanceKm: row.readNullable<double>('distance_km'),
              ),
          ],
        );
  }

  /// For the analysis of [workoutId]: working sets of the same exercises in
  /// finished workouts that started before it, grouped by exercise id
  /// (oldest first).
  Stream<Map<String, List<SetRecord>>> watchPreviousSets(String workoutId) {
    const sql = '''
      SELECT we.exercise_id, w.id AS workout_id, w.started_at, s.weight_kg,
             s.reps, s.duration_seconds, s.distance_km
      FROM exercise_sets s
      JOIN workout_exercises we ON we.id = s.workout_exercise_id
      JOIN workouts w ON w.id = we.workout_id
      WHERE we.exercise_id IN (
              SELECT exercise_id FROM workout_exercises
              WHERE workout_id = ?1 AND deleted_at IS NULL)
        AND w.id <> ?1
        AND w.started_at < (SELECT started_at FROM workouts WHERE id = ?1)
        AND s.deleted_at IS NULL AND we.deleted_at IS NULL
        AND w.deleted_at IS NULL AND w.ended_at IS NOT NULL
        AND s.is_warmup = 0
      ORDER BY w.started_at
    ''';
    return _db
        .customSelect(
          sql,
          variables: [Variable.withString(workoutId)],
          readsFrom: {_db.workouts, _db.workoutExercises, _db.exerciseSets},
        )
        .watch()
        .map((rows) {
          final byExercise = <String, List<SetRecord>>{};
          for (final row in rows) {
            byExercise
                .putIfAbsent(row.read<String>('exercise_id'), () => [])
                .add(
                  SetRecord(
                    workoutId: row.read<String>('workout_id'),
                    startedAt: row.read<DateTime>('started_at'),
                    weightKg: row.read<double>('weight_kg'),
                    reps: row.read<int>('reps'),
                    durationSeconds: row.readNullable<int>('duration_seconds'),
                    distanceKm: row.readNullable<double>('distance_km'),
                  ),
                );
          }
          return byExercise;
        });
  }

  // ---------------------------------------------------------------------------
  // Exercises inside a workout
  // ---------------------------------------------------------------------------

  /// Adds an exercise at the end of the workout.
  Future<WorkoutExercise> addExercise({
    required String workoutId,
    required String exerciseId,
  }) {
    return _db.transaction(() async {
      final maxOrder = _db.workoutExercises.orderIndex.max();
      final row =
          await (_db.selectOnly(_db.workoutExercises)
                ..addColumns([maxOrder])
                ..where(
                  _db.workoutExercises.workoutId.equals(workoutId) &
                      _db.workoutExercises.deletedAt.isNull(),
                ))
              .getSingle();
      final nextOrder = (row.read(maxOrder) ?? -1) + 1;

      final now = _now();
      return _db
          .into(_db.workoutExercises)
          .insertReturning(
            WorkoutExercisesCompanion.insert(
              workoutId: workoutId,
              exerciseId: exerciseId,
              orderIndex: nextOrder,
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    });
  }

  /// Removes an exercise (and its sets) from the workout.
  Future<void> removeExercise(String workoutExerciseId) {
    return _db.transaction(() async {
      final now = _now();
      await (_db.update(_db.exerciseSets)..where(
            (s) =>
                s.workoutExerciseId.equals(workoutExerciseId) &
                s.deletedAt.isNull(),
          ))
          .write(_softDeleteSet(now));
      await (_db.update(
        _db.workoutExercises,
      )..where((e) => e.id.equals(workoutExerciseId))).write(
        WorkoutExercisesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Sets
  // ---------------------------------------------------------------------------

  /// Adds a set at the end of the exercise. [weightKg] = 0 means bodyweight.
  /// Timed and cardio exercises pass [durationSeconds] (and maybe
  /// [distanceKm]) with reps = 0.
  Future<ExerciseSet> addSet({
    required String workoutExerciseId,
    required int reps,
    double weightKg = 0,
    bool isWarmup = false,
    int? durationSeconds,
    double? distanceKm,
  }) {
    _validateSet(
      reps: reps,
      weightKg: weightKg,
      durationSeconds: durationSeconds,
      distanceKm: distanceKm,
    );
    return _db.transaction(() async {
      final maxNumber = _db.exerciseSets.setNumber.max();
      final row =
          await (_db.selectOnly(_db.exerciseSets)
                ..addColumns([maxNumber])
                ..where(
                  _db.exerciseSets.workoutExerciseId.equals(workoutExerciseId) &
                      _db.exerciseSets.deletedAt.isNull(),
                ))
              .getSingle();
      final nextNumber = (row.read(maxNumber) ?? 0) + 1;

      final now = _now();
      return _db
          .into(_db.exerciseSets)
          .insertReturning(
            ExerciseSetsCompanion.insert(
              workoutExerciseId: workoutExerciseId,
              setNumber: nextNumber,
              reps: reps,
              weightKg: Value(weightKg),
              isWarmup: Value(isWarmup),
              durationSeconds: Value(durationSeconds),
              distanceKm: Value(distanceKm),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    });
  }

  /// Changes only the values that are passed (null = keep the current one).
  /// Duration and distance use Drift's [Value] because null is a valid new
  /// value for them ("no distance"): `Value(null)` clears, absent keeps.
  Future<void> updateSet(
    String setId, {
    int? reps,
    double? weightKg,
    bool? isWarmup,
    Value<int?> durationSeconds = const Value.absent(),
    Value<double?> distanceKm = const Value.absent(),
  }) async {
    _validateSet(
      reps: reps,
      weightKg: weightKg,
      durationSeconds: durationSeconds.present ? durationSeconds.value : null,
      distanceKm: distanceKm.present ? distanceKm.value : null,
    );
    await (_db.update(
      _db.exerciseSets,
    )..where((s) => s.id.equals(setId))).write(
      ExerciseSetsCompanion(
        reps: Value.absentIfNull(reps),
        weightKg: Value.absentIfNull(weightKg),
        isWarmup: Value.absentIfNull(isWarmup),
        durationSeconds: durationSeconds,
        distanceKm: distanceKm,
        updatedAt: Value(_now()),
      ),
    );
  }

  /// Deletes a set and renumbers the remaining ones (1, 2, 3… without gaps).
  Future<void> deleteSet(String setId) {
    return _db.transaction(() async {
      final deleted = await (_db.select(
        _db.exerciseSets,
      )..where((s) => s.id.equals(setId))).getSingle();

      final now = _now();
      await (_db.update(
        _db.exerciseSets,
      )..where((s) => s.id.equals(setId))).write(_softDeleteSet(now));

      final remaining =
          await (_db.select(_db.exerciseSets)
                ..where(
                  (s) =>
                      s.workoutExerciseId.equals(deleted.workoutExerciseId) &
                      s.deletedAt.isNull(),
                )
                ..orderBy([(s) => OrderingTerm.asc(s.setNumber)]))
              .get();

      for (var i = 0; i < remaining.length; i++) {
        final expected = i + 1;
        if (remaining[i].setNumber == expected) continue;
        await (_db.update(
          _db.exerciseSets,
        )..where((s) => s.id.equals(remaining[i].id))).write(
          ExerciseSetsCompanion(
            setNumber: Value(expected),
            updatedAt: Value(now),
          ),
        );
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  SimpleSelectStatement<$WorkoutsTable, Workout> _activeWorkoutQuery() {
    return _db.select(_db.workouts)
      ..where((w) => w.endedAt.isNull() & w.deletedAt.isNull())
      ..orderBy([(w) => OrderingTerm.desc(w.startedAt)])
      ..limit(1);
  }

  ExerciseSetsCompanion _softDeleteSet(DateTime now) =>
      ExerciseSetsCompanion(deletedAt: Value(now), updatedAt: Value(now));

  void _validateSet({
    int? reps,
    double? weightKg,
    int? durationSeconds,
    double? distanceKm,
  }) {
    if (durationSeconds != null && durationSeconds < 0) {
      throw ArgumentError.value(durationSeconds, 'durationSeconds', '>= 0');
    }
    if (distanceKm != null && distanceKm < 0) {
      throw ArgumentError.value(distanceKm, 'distanceKm', 'must be >= 0');
    }
    if (reps != null && reps < 0) {
      throw ArgumentError.value(reps, 'reps', 'must be >= 0');
    }
    if (weightKg != null && weightKg < 0) {
      throw ArgumentError.value(weightKg, 'weightKg', 'must be >= 0');
    }
  }

  /// One single SQL query (with JOINs) that brings the workout, its
  /// exercises and their sets. Drift re-runs it whenever any of these
  /// tables change, and we group the flat rows into a [WorkoutDetail].
  Stream<WorkoutDetail?> _watchDetail(Expression<bool> workoutFilter) {
    final w = _db.workouts;
    final we = _db.workoutExercises;
    final e = _db.exercises;
    final s = _db.exerciseSets;

    final query =
        _db.select(w).join([
            leftOuterJoin(
              we,
              we.workoutId.equalsExp(w.id) & we.deletedAt.isNull(),
            ),
            leftOuterJoin(e, e.id.equalsExp(we.exerciseId)),
            leftOuterJoin(
              s,
              s.workoutExerciseId.equalsExp(we.id) & s.deletedAt.isNull(),
            ),
          ])
          ..where(workoutFilter & w.deletedAt.isNull())
          ..orderBy([
            OrderingTerm.desc(w.startedAt),
            OrderingTerm.asc(we.orderIndex),
            OrderingTerm.asc(s.setNumber),
          ]);

    return query.watch().map(_groupRows);
  }

  WorkoutDetail? _groupRows(List<TypedResult> rows) {
    if (rows.isEmpty) return null;

    // Rows are ordered newest workout first; keep only that workout.
    final workout = rows.first.readTable(_db.workouts);

    // Map literals keep insertion order, so exercises stay in orderIndex order.
    final entries = <String, WorkoutExercise>{};
    final exercises = <String, Exercise>{};
    final sets = <String, List<ExerciseSet>>{};

    for (final row in rows) {
      if (row.readTable(_db.workouts).id != workout.id) continue;
      final entry = row.readTableOrNull(_db.workoutExercises);
      if (entry == null) continue; // workout with no exercises yet

      entries[entry.id] = entry;
      exercises[entry.id] = row.readTable(_db.exercises);
      final set = row.readTableOrNull(_db.exerciseSets);
      final entrySets = sets.putIfAbsent(entry.id, () => []);
      if (set != null) entrySets.add(set);
    }

    return WorkoutDetail(
      workout: workout,
      exercises: [
        for (final id in entries.keys)
          WorkoutExerciseDetail(
            entry: entries[id]!,
            exercise: exercises[id]!,
            sets: sets[id]!,
          ),
      ],
    );
  }
}
