import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import 'routine_models.dart';

final routineRepositoryProvider = Provider<RoutineRepository>(
  (ref) => RoutineRepository(ref.watch(appDatabaseProvider)),
);

class RoutineRepository {
  RoutineRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// Saves a new routine and makes it the active one. The previous routine
  /// is kept (inactive): old workouts still point to its days.
  Future<Routine> saveRoutine(RoutineDraft draft) {
    return _db.transaction(() async {
      final now = _clock().toUtc();
      await (_db.update(
        _db.routines,
      )..where((r) => r.isActive.equals(true) & r.deletedAt.isNull())).write(
        RoutinesCompanion(isActive: const Value(false), updatedAt: Value(now)),
      );

      final routine = await _db
          .into(_db.routines)
          .insertReturning(
            RoutinesCompanion.insert(
              name: draft.name,
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );

      for (final (dayIndex, dayDraft) in draft.days.indexed) {
        final day = await _db
            .into(_db.routineDays)
            .insertReturning(
              RoutineDaysCompanion.insert(
                routineId: routine.id,
                dayIndex: dayIndex,
                name: dayDraft.name,
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
        await _insertExercises(day.id, dayDraft.exercises, now);
      }
      return routine;
    });
  }

  /// Adds [draft] as the last day of [routineId] (e.g. a workout saved as a
  /// routine day).
  Future<RoutineDay> addDay(String routineId, RoutineDayDraft draft) {
    return _db.transaction(() async {
      final now = _clock().toUtc();
      final d = _db.routineDays;
      final maxIndex = d.dayIndex.max();
      final last =
          await (_db.selectOnly(d)
                ..addColumns([maxIndex])
                ..where(d.routineId.equals(routineId) & d.deletedAt.isNull()))
              .map((row) => row.read(maxIndex))
              .getSingle();
      final day = await _db
          .into(d)
          .insertReturning(
            RoutineDaysCompanion.insert(
              routineId: routineId,
              dayIndex: (last ?? -1) + 1,
              name: draft.name,
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      await _insertExercises(day.id, draft.exercises, now);
      return day;
    });
  }

  /// Removes one day (soft delete) with its exercises. Old workouts keep
  /// pointing to it, so the history is not affected.
  Future<void> removeDay(String dayId) {
    return _db.transaction(() async {
      final now = _clock().toUtc();
      await _softDeleteExercises(
        _db.routineDayExercises.routineDayId.equals(dayId),
        now,
      );
      await (_db.update(
        _db.routineDays,
      )..where((d) => d.id.equals(dayId))).write(
        RoutineDaysCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
    });
  }

  /// All saved routines, newest first ("Mis rutinas").
  Stream<List<RoutineSummary>> watchRoutines() {
    final r = _db.routines;
    final d = _db.routineDays;
    final dayCount = d.id.count();
    final query =
        _db.select(r).join([
            leftOuterJoin(
              d,
              d.routineId.equalsExp(r.id) & d.deletedAt.isNull(),
              useColumns: false,
            ),
          ])
          ..addColumns([dayCount])
          ..where(r.deletedAt.isNull())
          ..groupBy([r.id])
          ..orderBy([OrderingTerm.desc(r.createdAt)]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          RoutineSummary(
            routine: row.readTable(r),
            dayCount: row.read(dayCount) ?? 0,
          ),
      ],
    );
  }

  /// Makes [routineId] the active routine (only one can be active).
  Future<void> activateRoutine(String routineId) {
    return _db.transaction(() async {
      final now = _clock().toUtc();
      await (_db.update(_db.routines)..where(
            (r) =>
                r.isActive.equals(true) &
                r.deletedAt.isNull() &
                r.id.equals(routineId).not(),
          ))
          .write(
            RoutinesCompanion(
              isActive: const Value(false),
              updatedAt: Value(now),
            ),
          );
      await (_db.update(
        _db.routines,
      )..where((r) => r.id.equals(routineId))).write(
        RoutinesCompanion(isActive: const Value(true), updatedAt: Value(now)),
      );
    });
  }

  /// Deletes a routine (soft delete) with its days and exercises.
  Future<void> deleteRoutine(String routineId) {
    return _db.transaction(() async {
      final now = _clock().toUtc();
      final dayIds = _db.selectOnly(_db.routineDays)
        ..addColumns([_db.routineDays.id])
        ..where(_db.routineDays.routineId.equals(routineId));
      await _softDeleteExercises(
        _db.routineDayExercises.routineDayId.isInQuery(dayIds),
        now,
      );
      await (_db.update(
            _db.routineDays,
          )..where((d) => d.routineId.equals(routineId) & d.deletedAt.isNull()))
          .write(
            RoutineDaysCompanion(deletedAt: Value(now), updatedAt: Value(now)),
          );
      await (_db.update(
        _db.routines,
      )..where((r) => r.id.equals(routineId))).write(
        RoutinesCompanion(
          isActive: const Value(false),
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    });
  }

  Future<void> _softDeleteExercises(Expression<bool> filter, DateTime now) {
    return (_db.update(
      _db.routineDayExercises,
    )..where((x) => filter & x.deletedAt.isNull())).write(
      RoutineDayExercisesCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> _insertExercises(
    String dayId,
    List<RoutineExerciseDraft> exercises,
    DateTime now,
  ) {
    return _db.batch((batch) {
      batch.insertAll(_db.routineDayExercises, [
        for (final (order, e) in exercises.indexed)
          RoutineDayExercisesCompanion.insert(
            routineDayId: dayId,
            exerciseId: e.exerciseId,
            orderIndex: order,
            sets: e.sets,
            repsMin: e.repsMin,
            repsMax: e.repsMax,
            restSeconds: e.restSeconds,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
      ]);
    });
  }

  /// The active routine (or null), updated on every change.
  Stream<RoutineDetail?> watchActiveRoutine() {
    final r = _db.routines;
    final d = _db.routineDays;
    final x = _db.routineDayExercises;
    final e = _db.exercises;

    final query =
        _db.select(r).join([
            innerJoin(d, d.routineId.equalsExp(r.id) & d.deletedAt.isNull()),
            innerJoin(x, x.routineDayId.equalsExp(d.id) & x.deletedAt.isNull()),
            innerJoin(e, e.id.equalsExp(x.exerciseId)),
          ])
          ..where(r.isActive.equals(true) & r.deletedAt.isNull())
          ..orderBy([
            OrderingTerm.desc(r.createdAt),
            OrderingTerm.asc(d.dayIndex),
            OrderingTerm.asc(x.orderIndex),
          ]);

    return query.watch().map((rows) {
      if (rows.isEmpty) return null;
      final routine = rows.first.readTable(r);
      final days = <String, RoutineDay>{};
      final exercises = <String, List<RoutineExerciseDetail>>{};
      for (final row in rows) {
        if (row.readTable(r).id != routine.id) continue;
        final day = row.readTable(d);
        days[day.id] = day;
        exercises
            .putIfAbsent(day.id, () => [])
            .add(
              RoutineExerciseDetail(
                entry: row.readTable(x),
                exercise: row.readTable(e),
              ),
            );
      }
      return RoutineDetail(
        routine: routine,
        days: [
          for (final day in days.values)
            RoutineDayDetail(day: day, exercises: exercises[day.id]!),
        ],
      );
    });
  }
}
