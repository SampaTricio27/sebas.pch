/// Which Biggie (and which line) the home screen shows. Pure logic.
library;

import '../../history/domain/training_stats.dart';

enum HomeGreeting {
  /// A workout is in progress: the usual "en curso desde…" text.
  inProgress,

  /// Last workout long ago: «Te extrañé en el gym» (never guilt).
  missedYou,

  /// Streak active: «¡Racha!».
  streak,

  /// A routine day comes next: «¡Epa! Hoy toca…».
  nextDay,

  /// Default hint.
  ready,
}

/// After this many days without training, Biggie misses you.
const missedYouAfterDays = 10;

HomeGreeting homeGreeting({
  required bool workoutInProgress,
  required List<DateTime> trainingDays,
  required DateTime now,
  required bool hasNextDay,
}) {
  if (workoutInProgress) return HomeGreeting.inProgress;
  if (trainingDays.isNotEmpty) {
    final last = trainingDays.reduce((a, b) => a.isAfter(b) ? a : b);
    if (now.difference(last).inDays >= missedYouAfterDays) {
      return HomeGreeting.missedYou;
    }
    if (weeklyStreak(trainingDays, now).current > 0) return HomeGreeting.streak;
  }
  return hasNextDay ? HomeGreeting.nextDay : HomeGreeting.ready;
}
