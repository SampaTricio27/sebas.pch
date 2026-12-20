import 'dart:async';

import 'package:drift/drift.dart' show Value;

import 'package:gym_app/core/database/app_database.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/features/exercises/data/exercise_repository.dart';
import 'package:gym_app/features/progress/domain/progress.dart';
import 'package:gym_app/features/workouts/data/workout_models.dart';
import 'package:gym_app/features/workouts/data/workout_repository.dart';

final _epoch = DateTime.utc(2026);

Exercise fakeExercise(
  String id,
  String name,
  MuscleGroup muscle, {
  ExerciseTracking tracking = ExerciseTracking.weightReps,
}) => Exercise(
  id: id,
  createdAt: _epoch,
  updatedAt: _epoch,
  name: name,
  muscleGroup: muscle,
  equipment: Equipment.barbell,
  isCustom: false,
  tracking: tracking,
);

/// A tiny catalog for widget tests.
final fakeCatalog = [
  fakeExercise('bench', 'Press de banca', MuscleGroup.chest),
  fakeExercise('squat', 'Sentadilla con barra', MuscleGroup.quadriceps),
  fakeExercise('row', 'Remo con barra', MuscleGroup.back),
  fakeExercise(
    'treadmill',
    'Caminadora',
    MuscleGroup.cardio,
    tracking: ExerciseTracking.cardio,
  ),
  fakeExercise(
    'plank',
    'Plancha',
    MuscleGroup.abs,
    tracking: ExerciseTracking.time,
  ),
];

/// In-memory stand-in for [ExerciseRepository].
class FakeExerciseRepository implements ExerciseRepository {
  @override
  Stream<List<Exercise>> watchAll() => Stream.value(fakeCatalog);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// In-memory stand-in for [WorkoutRepository], used by widget tests.
///
/// Widget tests check the UI only; the real repository is tested against a
/// real database in `workout_repository_test.dart`. Methods a test does not
/// need fall into [noSuchMethod] and fail loudly if called.
class FakeWorkoutRepository implements WorkoutRepository {
  FakeWorkoutRepository({
    Workout? activeWorkout,
    List<WorkoutSummary> history = const [],
    Map<String, WorkoutDetail> details = const {},
    this.trainedExercises = const [],
    this.exerciseSets = const {},
    this.previousSets = const {},
  }) : _active = activeWorkout,
       _history = [...history],
       _details = {...details};

  final List<WorkoutSummary> _history;

  /// Data for the progress charts.
  final List<TrainedExercise> trainedExercises;
  final Map<String, List<SetRecord>> exerciseSets;

  /// For the analysis: workout id → (exercise id → earlier sets).
  final Map<String, Map<String, List<SetRecord>>> previousSets;

  @override
  Stream<Map<String, List<SetRecord>>> watchPreviousSets(String workoutId) =>
      Stream.value(previousSets[workoutId] ?? const {});

  @override
  Stream<List<TrainedExercise>> watchTrainedExercises() =>
      Stream.value(trainedExercises);

  @override
  Stream<List<SetRecord>> watchExerciseSets(String exerciseId) =>
      Stream.value(exerciseSets[exerciseId] ?? const []);
  final Map<String, WorkoutDetail> _details;

  Workout? _active;
  final _entries = <WorkoutExercise>[];

  /// Ids of the exercises added to the active workout, in order.
  List<String> get entryIds => [for (final e in _entries) e.id];
  final _sets = <ExerciseSet>[];
  final _changes = StreamController<WorkoutDetail?>.broadcast();
  var _nextId = 0;

  final finishedIds = <String>[];
  final discardedIds = <String>[];

  List<ExerciseSet> get sets => List.unmodifiable(_sets);

  String _id(String prefix) => '$prefix${_nextId++}';

  WorkoutDetail? get _detail {
    final active = _active;
    if (active == null) return null;
    return WorkoutDetail(
      workout: active,
      exercises: [
        for (final entry in _entries)
          WorkoutExerciseDetail(
            entry: entry,
            exercise: fakeCatalog.firstWhere((e) => e.id == entry.exerciseId),
            sets: [
              for (final s in _sets)
                if (s.workoutExerciseId == entry.id) s,
            ]..sort((a, b) => a.setNumber.compareTo(b.setNumber)),
          ),
      ],
    );
  }

  void _emit() => _changes.add(_detail);

  static Workout newWorkout({String id = 'w1', DateTime? startedAt}) {
    final now = DateTime.now().toUtc();
    return Workout(
      id: id,
      createdAt: now,
      updatedAt: now,
      startedAt: startedAt ?? now,
    );
  }

  final startedFromRoutine = <String?>[];

  @override
  Future<Workout> startWorkout({
    String? name,
    String? routineDayId,
    List<PlannedWorkoutExercise> exercises = const [],
  }) async {
    if (_active == null) {
      _active = newWorkout().copyWith(name: Value(name));
      startedFromRoutine.add(routineDayId);
      for (final e in exercises) {
        _entries.add(
          WorkoutExercise(
            id: _id('we'),
            createdAt: _epoch,
            updatedAt: _epoch,
            workoutId: _active!.id,
            exerciseId: e.exerciseId,
            orderIndex: _entries.length,
            targetSets: e.targetSets,
            targetRepsMin: e.targetRepsMin,
            targetRepsMax: e.targetRepsMax,
          ),
        );
      }
    }
    _emit();
    return _active!;
  }

  String? lastRoutineDayId;

  @override
  Stream<String?> watchLastRoutineDayId() => Stream.value(lastRoutineDayId);

  @override
  Future<void> finishWorkout(String workoutId) async {
    finishedIds.add(workoutId);
    // Keep it, finished, so its detail screen can show it.
    if (_detail case final d?) {
      _details[workoutId] = WorkoutDetail(
        workout: d.workout.copyWith(endedAt: Value(DateTime.now().toUtc())),
        exercises: d.exercises,
      );
    }
    _active = null;
    _emit();
  }

  @override
  Future<void> discardWorkout(String workoutId) async {
    discardedIds.add(workoutId);
    _history.removeWhere((w) => w.id == workoutId);
    _details.remove(workoutId);
    if (_active?.id == workoutId) _active = null;
    _emit();
  }

  @override
  Stream<List<WorkoutSummary>> watchHistory() async* {
    yield List.of(_history);
    await for (final _ in _changes.stream) {
      yield List.of(_history);
    }
  }

  @override
  Stream<WorkoutDetail?> watchWorkout(String workoutId) async* {
    yield _details[workoutId];
    await for (final _ in _changes.stream) {
      yield _details[workoutId];
    }
  }

  @override
  Stream<WorkoutDetail?> watchActiveWorkout() async* {
    yield _detail;
    yield* _changes.stream;
  }

  @override
  Future<WorkoutExercise> addExercise({
    required String workoutId,
    required String exerciseId,
  }) async {
    final entry = WorkoutExercise(
      id: _id('we'),
      createdAt: _epoch,
      updatedAt: _epoch,
      workoutId: workoutId,
      exerciseId: exerciseId,
      orderIndex: _entries.length,
    );
    _entries.add(entry);
    _emit();
    return entry;
  }

  @override
  Future<void> removeExercise(String workoutExerciseId) async {
    _entries.removeWhere((e) => e.id == workoutExerciseId);
    _sets.removeWhere((s) => s.workoutExerciseId == workoutExerciseId);
    _emit();
  }

  @override
  Future<ExerciseSet> addSet({
    required String workoutExerciseId,
    required int reps,
    double weightKg = 0,
    bool isWarmup = false,
    int? durationSeconds,
    double? distanceKm,
  }) async {
    final set = ExerciseSet(
      id: _id('s'),
      createdAt: _epoch,
      updatedAt: _epoch,
      workoutExerciseId: workoutExerciseId,
      setNumber:
          _sets.where((s) => s.workoutExerciseId == workoutExerciseId).length +
          1,
      reps: reps,
      weightKg: weightKg,
      isWarmup: isWarmup,
      durationSeconds: durationSeconds,
      distanceKm: distanceKm,
    );
    _sets.add(set);
    _emit();
    return set;
  }

  @override
  Future<void> updateSet(
    String setId, {
    int? reps,
    double? weightKg,
    bool? isWarmup,
    Value<int?> durationSeconds = const Value.absent(),
    Value<double?> distanceKm = const Value.absent(),
  }) async {
    final index = _sets.indexWhere((s) => s.id == setId);
    _sets[index] = _sets[index].copyWith(
      reps: reps,
      weightKg: weightKg,
      isWarmup: isWarmup,
      durationSeconds: durationSeconds,
      distanceKm: distanceKm,
    );
    _emit();
  }

  @override
  Future<void> deleteSet(String setId) async {
    final removed = _sets.firstWhere((s) => s.id == setId);
    _sets.remove(removed);
    var number = 1;
    for (var i = 0; i < _sets.length; i++) {
      if (_sets[i].workoutExerciseId == removed.workoutExerciseId) {
        _sets[i] = _sets[i].copyWith(setNumber: number++);
      }
    }
    _emit();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
