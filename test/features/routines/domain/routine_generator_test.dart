import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/core/database/seed/default_exercises.dart';
import 'package:gym_app/features/routines/domain/routine_generator.dart';

RoutineRequest request({
  FitnessGoal goal = FitnessGoal.recomp,
  ExperienceLevel experience = ExperienceLevel.beginner,
  int days = 3,
  TrainingLocation location = TrainingLocation.gym,
}) => RoutineRequest(
  goal: goal,
  experience: experience,
  daysPerWeek: days,
  location: location,
);

/// Every combination the questionnaire can produce.
Iterable<RoutineRequest> allRequests() sync* {
  for (final goal in FitnessGoal.values) {
    for (final experience in ExperienceLevel.values) {
      for (var days = 1; days <= 7; days++) {
        for (final location in TrainingLocation.values) {
          yield request(
            goal: goal,
            experience: experience,
            days: days,
            location: location,
          );
        }
      }
    }
  }
}

void main() {
  test('every exercise exists in the seeded catalog', () {
    for (final r in allRequests()) {
      for (final day in generateRoutine(r).days) {
        for (final e in day.exercises) {
          expect(defaultExerciseKeys, contains(e.exerciseKey));
        }
      }
    }
  });

  test('no exercise repeats within a day, and no day is too short', () {
    for (final r in allRequests()) {
      for (final day in generateRoutine(r).days) {
        final keys = day.exercises.map((e) => e.exerciseKey).toList();
        expect(keys.toSet().length, keys.length);
        expect(keys.length, greaterThanOrEqualTo(4));
      }
    }
  });

  test('home routines need no equipment', () {
    const allowed = {Equipment.bodyweight, Equipment.other};
    for (final r in allRequests().where(
      (r) => r.location == TrainingLocation.home,
    )) {
      for (final day in generateRoutine(r).days) {
        for (final e in day.exercises) {
          expect(
            allowed,
            contains(defaultExerciseEquipment[e.exerciseKey]),
            reason: e.exerciseKey,
          );
        }
      }
    }
  });

  test('split depends on the days per week', () {
    List<DayKind> kinds(int days) => generateRoutine(
      request(days: days, experience: ExperienceLevel.intermediate),
    ).days.map((d) => d.kind).toList();

    expect(kinds(3), everyElement(DayKind.fullBody));
    expect(kinds(4), [
      DayKind.upper,
      DayKind.lower,
      DayKind.upper,
      DayKind.lower,
    ]);
    expect(kinds(5), hasLength(5));
    expect(kinds(6), [
      DayKind.push,
      DayKind.pull,
      DayKind.legs,
      DayKind.push,
      DayKind.pull,
      DayKind.legs,
    ]);
  });

  test('at home it is always full body', () {
    final routine = generateRoutine(
      request(
        days: 5,
        experience: ExperienceLevel.advanced,
        location: TrainingLocation.home,
      ),
    );
    expect(routine.days.map((d) => d.kind), everyElement(DayKind.fullBody));
    expect(routine.days.map((d) => d.variant), [0, 1, 2, 0, 1]);
  });

  test('beginners get at most 4 days', () {
    final routine = generateRoutine(request(days: 6));
    expect(routine.days, hasLength(4));
    expect(routine.daysWereCapped, isTrue);
    expect(generateRoutine(request(days: 3)).daysWereCapped, isFalse);
  });

  test('A and B days use different exercises', () {
    final days = generateRoutine(request(days: 2)).days;
    final a = days[0].exercises.map((e) => e.exerciseKey).toSet();
    final b = days[1].exercises.map((e) => e.exerciseKey).toSet();
    expect(a.intersection(b), isEmpty);
  });

  test('rep ranges follow the goal and the place', () {
    PlannedExercise first(RoutineRequest r) =>
        generateRoutine(r).days.first.exercises.first;

    final bulk = first(request(goal: FitnessGoal.bulk));
    expect((bulk.repsMin, bulk.repsMax), (6, 10));
    final recomp = first(request(goal: FitnessGoal.recomp));
    expect((recomp.repsMin, recomp.repsMax), (8, 12));
    final home = first(request(location: TrainingLocation.home));
    expect((home.repsMin, home.repsMax), (10, 20));
    expect(home.exerciseKey, 'bodyweight_squat');
  });

  test('advanced lifters do more sets on compound lifts', () {
    final beginner = generateRoutine(request()).days.first.exercises.first;
    final advanced = generateRoutine(
      request(experience: ExperienceLevel.advanced),
    ).days.first.exercises.first;
    expect(advanced.sets, greaterThan(beginner.sets));
  });

  test('cutting adds a conditioning finisher', () {
    final cutDay = generateRoutine(request(goal: FitnessGoal.cut)).days.first;
    expect(cutDay.exercises.last.exerciseKey, 'kettlebell_swing');
  });
}
