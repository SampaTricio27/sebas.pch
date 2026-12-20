import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/features/progress/domain/progress.dart';

void main() {
  final d1 = DateTime.utc(2026, 12, 1);
  final d2 = DateTime.utc(2026, 12, 3);
  final d3 = DateTime.utc(2026, 12, 5);

  SetRecord set(String w, DateTime d, double kg, int reps) =>
      SetRecord(workoutId: w, startedAt: d, weightKg: kg, reps: reps);

  test('one point per workout with its heaviest set', () {
    final progress = exerciseProgress([
      set('w2', d2, 62.5, 5),
      set('w1', d1, 60, 8),
      set('w1', d1, 55, 10),
      set('w3', d3, 65, 3),
      set('w2', d2, 60, 8),
    ]);
    expect(progress.metric, ProgressMetric.weight);
    expect(progress.points, [
      ProgressPoint(d1, 60),
      ProgressPoint(d2, 62.5),
      ProgressPoint(d3, 65),
    ]);
    expect(progress.best!.weightKg, 65);
    expect(changeOf(progress.points), 5);
  });

  test('same weight: more reps is better', () {
    final progress = exerciseProgress([
      set('w1', d1, 60, 5),
      set('w1', d1, 60, 8),
    ]);
    expect(progress.best!.reps, 8);
  });

  test('bodyweight exercises are measured by reps', () {
    final progress = exerciseProgress([
      set('w1', d1, 0, 8),
      set('w1', d1, 0, 10),
      set('w2', d2, 0, 12),
    ]);
    expect(progress.metric, ProgressMetric.reps);
    expect(progress.points.map((p) => p.value), [10, 12]);
  });

  test('no sets, no points', () {
    final progress = exerciseProgress([]);
    expect(progress.points, isEmpty);
    expect(progress.best, isNull);
    expect(changeOf(progress.points), 0);
  });

  test('chart range leaves room and never goes below zero', () {
    final range = chartRange([ProgressPoint(d1, 60), ProgressPoint(d2, 80)]);
    expect(range.min, 58);
    expect(range.max, 82);

    final flat = chartRange([ProgressPoint(d1, 0.5)]);
    expect(flat.min, 0);
    expect(flat.max, 1.5);
  });

  SetRecord timed(String w, DateTime d, int seconds, [double? km]) => SetRecord(
    workoutId: w,
    startedAt: d,
    weightKg: 0,
    reps: 0,
    durationSeconds: seconds,
    distanceKm: km,
  );

  test('timed exercises are measured by their longest set', () {
    final progress = exerciseProgress([
      timed('w1', d1, 30),
      timed('w1', d1, 45),
      timed('w2', d2, 60),
    ], tracking: ExerciseTracking.time);
    expect(progress.metric, ProgressMetric.duration);
    expect(progress.points.map((p) => p.value), [45, 60]);
    expect(progress.best!.durationSeconds, 60);
  });

  test('cardio with distance is measured in km', () {
    final progress = exerciseProgress([
      timed('w1', d1, 1200, 2.5),
      timed('w2', d2, 1500, 3.1),
    ], tracking: ExerciseTracking.cardio);
    expect(progress.metric, ProgressMetric.distance);
    expect(progress.points.map((p) => p.value), [2.5, 3.1]);
  });

  test('cardio without distance is measured by time', () {
    final progress = exerciseProgress([
      timed('w1', d1, 1800),
    ], tracking: ExerciseTracking.cardio);
    expect(progress.metric, ProgressMetric.duration);
    expect(progress.points.single.value, 1800);
  });
}
