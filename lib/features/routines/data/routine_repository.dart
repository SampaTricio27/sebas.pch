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
        await _db.batch((batch) {
          batch.insertAll(_db.routineDayExercises, [
            for (final (order, e) in dayDraft.exercises.indexed)
              RoutineDayExercisesCompanion.insert(
                routineDayId: day.id,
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
      return routine;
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
