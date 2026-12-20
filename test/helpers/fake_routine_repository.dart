import 'dart:async';

import 'package:gym_app/core/database/app_database.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/core/database/seed/default_exercises.dart';
import 'package:gym_app/features/routines/data/routine_models.dart';
import 'package:gym_app/features/routines/data/routine_repository.dart';

final _date = DateTime.utc(2026);

/// In-memory stand-in for [RoutineRepository]. Exercise names in the saved
/// routine are their ids (tests check structure, not names).
class FakeRoutineRepository implements RoutineRepository {
  FakeRoutineRepository([this._active]);

  /// A repository that already has a 2-day routine.
  factory FakeRoutineRepository.withRoutine() {
    final repo = FakeRoutineRepository();
    repo._active = repo._toDetail(
      const RoutineDraft(
        name: 'Recomposición · 2 días',
        days: [
          RoutineDayDraft(
            name: 'Cuerpo completo A',
            exercises: [
              RoutineExerciseDraft(
                exerciseId: 'squat',
                sets: 3,
                repsMin: 8,
                repsMax: 12,
                restSeconds: 150,
              ),
              RoutineExerciseDraft(
                exerciseId: 'bench',
                sets: 3,
                repsMin: 8,
                repsMax: 12,
                restSeconds: 150,
              ),
            ],
          ),
          RoutineDayDraft(
            name: 'Cuerpo completo B',
            exercises: [
              RoutineExerciseDraft(
                exerciseId: 'row',
                sets: 3,
                repsMin: 8,
                repsMax: 12,
                restSeconds: 150,
              ),
            ],
          ),
        ],
      ),
    );
    return repo;
  }

  RoutineDetail? _active;
  final _changes = StreamController<RoutineDetail?>.broadcast();
  final savedDrafts = <RoutineDraft>[];

  RoutineDetail? get active => _active;

  @override
  Future<Routine> saveRoutine(RoutineDraft draft) async {
    savedDrafts.add(draft);
    _active = _toDetail(draft);
    _changes.add(_active);
    return _active!.routine;
  }

  @override
  Stream<RoutineDetail?> watchActiveRoutine() async* {
    yield _active;
    yield* _changes.stream;
  }

  RoutineDetail _toDetail(RoutineDraft draft) {
    final routineId = 'r${savedDrafts.length}';
    return RoutineDetail(
      routine: Routine(
        id: routineId,
        createdAt: _date,
        updatedAt: _date,
        name: draft.name,
        isActive: true,
      ),
      days: [
        for (final (i, day) in draft.days.indexed)
          RoutineDayDetail(
            day: RoutineDay(
              id: '$routineId-d$i',
              createdAt: _date,
              updatedAt: _date,
              routineId: routineId,
              dayIndex: i,
              name: day.name,
            ),
            exercises: [
              for (final (j, e) in day.exercises.indexed)
                RoutineExerciseDetail(
                  entry: RoutineDayExercise(
                    id: '$routineId-d$i-e$j',
                    createdAt: _date,
                    updatedAt: _date,
                    routineDayId: '$routineId-d$i',
                    exerciseId: e.exerciseId,
                    orderIndex: j,
                    sets: e.sets,
                    repsMin: e.repsMin,
                    repsMax: e.repsMax,
                    restSeconds: e.restSeconds,
                  ),
                  exercise: Exercise(
                    id: e.exerciseId,
                    createdAt: _date,
                    updatedAt: _date,
                    name:
                        defaultExerciseNamesById[e.exerciseId] ?? e.exerciseId,
                    muscleGroup: MuscleGroup.fullBody,
                    equipment: Equipment.other,
                    isCustom: false,
                    tracking: ExerciseTracking.weightReps,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
