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

  /// Routines that are not active, for "Mis rutinas".
  final inactive = <RoutineDetail>[];
  final _changes = StreamController<void>.broadcast();
  final savedDrafts = <RoutineDraft>[];
  final addedDays = <RoutineDayDraft>[];

  RoutineDetail? get active => _active;

  void _emit() => _changes.add(null);

  void _setActive(RoutineDetail? routine) {
    if (_active case final old?) {
      inactive.insert(0, _withActive(old, false));
    }
    _active = routine;
  }

  RoutineDetail _withActive(RoutineDetail r, bool isActive) => RoutineDetail(
    routine: r.routine.copyWith(isActive: isActive),
    days: r.days,
  );

  @override
  Future<Routine> saveRoutine(RoutineDraft draft) async {
    savedDrafts.add(draft);
    _setActive(_toDetail(draft));
    _emit();
    return _active!.routine;
  }

  @override
  Future<RoutineDay> addDay(String routineId, RoutineDayDraft draft) async {
    addedDays.add(draft);
    final routine = _active!;
    final withDay = _toDetail(
      RoutineDraft(name: routine.routine.name, days: [draft]),
      routineId: routineId,
      firstIndex: routine.days.length,
    );
    _active = RoutineDetail(
      routine: routine.routine,
      days: [...routine.days, ...withDay.days],
    );
    _emit();
    return withDay.days.single.day;
  }

  @override
  Future<void> removeDay(String dayId) async {
    final routine = _active!;
    _active = RoutineDetail(
      routine: routine.routine,
      days: [
        for (final d in routine.days)
          if (d.day.id != dayId) d,
      ],
    );
    _emit();
  }

  @override
  Stream<List<RoutineSummary>> watchRoutines() async* {
    List<RoutineSummary> list() => [
      for (final r in [?_active, ...inactive])
        RoutineSummary(routine: r.routine, dayCount: r.days.length),
    ];
    yield list();
    yield* _changes.stream.map((_) => list());
  }

  @override
  Future<void> activateRoutine(String routineId) async {
    final chosen = inactive.firstWhere((r) => r.routine.id == routineId);
    inactive.remove(chosen);
    _setActive(_withActive(chosen, true));
    _emit();
  }

  @override
  Future<void> deleteRoutine(String routineId) async {
    if (_active?.routine.id == routineId) _active = null;
    inactive.removeWhere((r) => r.routine.id == routineId);
    _emit();
  }

  @override
  Stream<RoutineDetail?> watchActiveRoutine() async* {
    yield _active;
    yield* _changes.stream.map((_) => _active);
  }

  RoutineDetail _toDetail(
    RoutineDraft draft, {
    String? routineId,
    int firstIndex = 0,
  }) {
    routineId ??= 'r${savedDrafts.length}';
    return RoutineDetail(
      routine: Routine(
        id: routineId,
        createdAt: _date,
        updatedAt: _date,
        name: draft.name,
        isActive: true,
      ),
      days: [
        for (final (j, day) in draft.days.indexed)
          _day(routineId, firstIndex + j, day),
      ],
    );
  }

  RoutineDayDetail _day(String routineId, int i, RoutineDayDraft day) =>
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
                name: defaultExerciseNamesById[e.exerciseId] ?? e.exerciseId,
                muscleGroup: MuscleGroup.fullBody,
                equipment: Equipment.other,
                isCustom: false,
                tracking: ExerciseTracking.weightReps,
              ),
            ),
        ],
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
