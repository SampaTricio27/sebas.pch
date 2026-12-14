import 'dart:async';

import 'package:gym_app/core/database/app_database.dart';
import 'package:gym_app/features/workouts/data/workout_models.dart';
import 'package:gym_app/features/workouts/data/workout_repository.dart';

/// In-memory stand-in for [WorkoutRepository], used by widget tests.
///
/// Widget tests check the UI only; the real repository is tested against a
/// real database in `workout_repository_test.dart`. Methods a test does not
/// need fall into [noSuchMethod] and fail loudly if called.
class FakeWorkoutRepository implements WorkoutRepository {
  FakeWorkoutRepository({Workout? activeWorkout}) : _active = activeWorkout;

  Workout? _active;
  final _changes = StreamController<WorkoutDetail?>.broadcast();

  final finishedIds = <String>[];
  final discardedIds = <String>[];

  WorkoutDetail? get _detail => _active == null
      ? null
      : WorkoutDetail(workout: _active!, exercises: const []);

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

  @override
  Future<Workout> startWorkout({String? name}) async {
    _active ??= newWorkout();
    _emit();
    return _active!;
  }

  @override
  Future<void> finishWorkout(String workoutId) async {
    finishedIds.add(workoutId);
    _active = null;
    _emit();
  }

  @override
  Future<void> discardWorkout(String workoutId) async {
    discardedIds.add(workoutId);
    _active = null;
    _emit();
  }

  @override
  Stream<WorkoutDetail?> watchActiveWorkout() async* {
    yield _detail;
    yield* _changes.stream;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
