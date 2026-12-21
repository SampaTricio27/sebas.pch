import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/home/domain/home_greeting.dart';

void main() {
  // Monday 21 December 2026.
  final now = DateTime(2026, 12, 21, 18);

  HomeGreeting greet(
    List<DateTime> days, {
    bool inProgress = false,
    bool next = false,
  }) => homeGreeting(
    workoutInProgress: inProgress,
    trainingDays: days,
    now: now,
    hasNextDay: next,
  );

  test('a workout in progress comes first', () {
    expect(greet([now], inProgress: true), HomeGreeting.inProgress);
  });

  test('new user: next day or default', () {
    expect(greet([]), HomeGreeting.ready);
    expect(greet([], next: true), HomeGreeting.nextDay);
  });

  test('trained last week: streak', () {
    expect(greet([DateTime(2026, 12, 17)], next: true), HomeGreeting.streak);
  });

  test('10 days or more without training: missed you', () {
    expect(greet([DateTime(2026, 12, 11, 18)]), HomeGreeting.missedYou);
    // 2 weeks ago is also outside the streak, but "missed you" wins.
    expect(greet([DateTime(2026, 12, 1)], next: true), HomeGreeting.missedYou);
  });

  test('streak broken but not 10 days yet: next day', () {
    // Last week had no workout; Dec 13 (Sunday two weeks ago) was 8 days ago.
    expect(
      greet([DateTime(2026, 12, 13, 18)], next: true),
      HomeGreeting.nextDay,
    );
  });
}
