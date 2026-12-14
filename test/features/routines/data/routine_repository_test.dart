import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/app_database.dart';
import 'package:gym_app/core/database/seed/default_exercises.dart';
import 'package:gym_app/features/routines/data/routine_models.dart';
import 'package:gym_app/features/routines/data/routine_repository.dart';
import 'package:gym_app/features/workouts/data/workout_models.dart';
import 'package:gym_app/features/workouts/data/workout_repository.dart';

RoutineExerciseDraft draftExercise(String key) => RoutineExerciseDraft(
  exerciseId: defaultExerciseId(key),
  sets: 3,
  repsMin: 8,
  repsMax: 12,
  restSeconds: 120,
);

RoutineDraft draft(String name) => RoutineDraft(
  name: name,
  days: [
    RoutineDayDraft(
      name: 'Cuerpo completo A',
      exercises: [draftExercise('squat'), draftExercise('bench_press')],
    ),
    RoutineDayDraft(
      name: 'Cuerpo completo B',
      exercises: [draftExercise('deadlift'), draftExercise('pull_up')],
    ),
  ],
);

void main() {
  late AppDatabase db;
  late RoutineRepository routines;
  late WorkoutRepository workouts;
  late DateTime now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 14, 18);
    routines = RoutineRepository(db, clock: () => now);
    workouts = WorkoutRepository(db, clock: () => now);
  });

  tearDown(() => db.close());

  test('no routine at first', () async {
    expect(await routines.watchActiveRoutine().first, isNull);
  });

  test('saves a routine with its days and exercises in order', () async {
    await routines.saveRoutine(draft('Recomposición · 2 días'));

    final detail = (await routines.watchActiveRoutine().first)!;
    expect(detail.routine.name, 'Recomposición · 2 días');
    expect(detail.days.map((d) => d.day.name), [
      'Cuerpo completo A',
      'Cuerpo completo B',
    ]);
    expect(detail.days.first.exercises.map((e) => e.exercise.name), [
      'Sentadilla con barra',
      'Press de banca',
    ]);
    expect(detail.days.first.exercises.first.entry.repsMax, 12);
  });

  test('a new routine replaces the active one', () async {
    await routines.saveRoutine(draft('Vieja'));
    now = now.add(const Duration(days: 30));
    await routines.saveRoutine(draft('Nueva'));

    final detail = (await routines.watchActiveRoutine().first)!;
    expect(detail.routine.name, 'Nueva');
    final all = await db.select(db.routines).get();
    expect(all.where((r) => r.isActive), hasLength(1));
    expect(all, hasLength(2)); // the old one is kept for history
  });

  test('a workout from a routine day starts with its exercises', () async {
    await routines.saveRoutine(draft('Rutina'));
    final day = (await routines.watchActiveRoutine().first)!.days.first;

    final workout = await workouts.startWorkout(
      name: day.day.name,
      routineDayId: day.day.id,
      exercises: [
        for (final e in day.exercises)
          PlannedWorkoutExercise(
            exerciseId: e.entry.exerciseId,
            targetSets: e.entry.sets,
            targetRepsMin: e.entry.repsMin,
            targetRepsMax: e.entry.repsMax,
          ),
      ],
    );
    expect(workout.routineDayId, day.day.id);

    final active = (await workouts.watchActiveWorkout().first)!;
    expect(active.exercises.map((e) => e.exercise.name), [
      'Sentadilla con barra',
      'Press de banca',
    ]);
    expect(active.exercises.first.entry.targetSets, 3);
    expect(active.exercises.first.entry.targetRepsMin, 8);
  });

  test('remembers the last routine day trained', () async {
    await routines.saveRoutine(draft('Rutina'));
    final days = (await routines.watchActiveRoutine().first)!.days;
    expect(await workouts.watchLastRoutineDayId().first, isNull);

    final first = await workouts.startWorkout(routineDayId: days[0].day.id);
    await workouts.finishWorkout(first.id);
    expect(await workouts.watchLastRoutineDayId().first, days[0].day.id);

    // A free workout afterwards does not change it.
    now = now.add(const Duration(days: 1));
    final free = await workouts.startWorkout();
    await workouts.finishWorkout(free.id);
    expect(await workouts.watchLastRoutineDayId().first, days[0].day.id);

    // Unfinished workouts do not count.
    now = now.add(const Duration(days: 1));
    await workouts.startWorkout(routineDayId: days[1].day.id);
    expect(await workouts.watchLastRoutineDayId().first, days[0].day.id);
  });
}
