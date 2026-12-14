import '../../../core/database/enums.dart';

/// The type of a training day. The UI turns it into a Spanish name.
enum DayKind { fullBody, upper, lower, push, pull, legs }

/// What the generator needs (taken from the user's profile or a preset).
class RoutineRequest {
  const RoutineRequest({
    required this.goal,
    required this.experience,
    required this.daysPerWeek,
    required this.location,
  });

  final FitnessGoal goal;
  final ExperienceLevel experience;
  final int daysPerWeek;
  final TrainingLocation location;
}

class PlannedExercise {
  const PlannedExercise({
    required this.exerciseKey,
    required this.sets,
    required this.repsMin,
    required this.repsMax,
    required this.restSeconds,
  });

  /// Key of a seeded exercise (see `default_exercises.dart`).
  final String exerciseKey;
  final int sets;
  final int repsMin;
  final int repsMax;
  final int restSeconds;
}

class PlannedDay {
  const PlannedDay({
    required this.kind,
    required this.variant,
    required this.exercises,
  });

  final DayKind kind;

  /// 0 = A, 1 = B, 2 = C: same kind of day with different exercises.
  final int variant;
  final List<PlannedExercise> exercises;
}

class PlannedRoutine {
  const PlannedRoutine({required this.days, required this.daysWereCapped});

  final List<PlannedDay> days;

  /// The user asked for more days than recommended for their level.
  final bool daysWereCapped;
}

/// Builds a routine with simple, well-known rules. No internet needed.
PlannedRoutine generateRoutine(RoutineRequest request) {
  final maxDays = request.experience == ExperienceLevel.beginner ? 4 : 6;
  final days = request.daysPerWeek.clamp(1, maxDays);

  final split = request.location == TrainingLocation.home
      ? _homeSplitFor(days)
      : _splitFor(days);
  return PlannedRoutine(
    daysWereCapped: request.daysPerWeek > maxDays,
    days: [
      for (final (kind, variant) in split)
        PlannedDay(
          kind: kind,
          variant: variant,
          exercises: _buildDay(kind, variant, request),
        ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Split: which days, depending on how many days per week.
// ---------------------------------------------------------------------------

List<(DayKind, int)> _splitFor(int days) => switch (days) {
  1 => [(DayKind.fullBody, 0)],
  2 => [(DayKind.fullBody, 0), (DayKind.fullBody, 1)],
  3 => [(DayKind.fullBody, 0), (DayKind.fullBody, 1), (DayKind.fullBody, 2)],
  4 => [
    (DayKind.upper, 0),
    (DayKind.lower, 0),
    (DayKind.upper, 1),
    (DayKind.lower, 1),
  ],
  5 => [
    (DayKind.upper, 0),
    (DayKind.lower, 0),
    (DayKind.push, 0),
    (DayKind.pull, 0),
    (DayKind.legs, 0),
  ],
  _ => [
    (DayKind.push, 0),
    (DayKind.pull, 0),
    (DayKind.legs, 0),
    (DayKind.push, 1),
    (DayKind.pull, 1),
    (DayKind.legs, 1),
  ],
};

/// At home without equipment there are few pulling or isolation options,
/// so splitting by muscle makes no sense: always full body, rotating A/B/C.
List<(DayKind, int)> _homeSplitFor(int days) => [
  for (var i = 0; i < days; i++) (DayKind.fullBody, i % 3),
];

// ---------------------------------------------------------------------------
// Movement patterns: each day is a list of patterns, and each pattern has
// gym and home (no equipment) exercises.
// ---------------------------------------------------------------------------

enum _Pattern {
  squat,
  hinge,
  lunge,
  horizontalPush,
  verticalPush,
  horizontalPull,
  verticalPull,
  chestIsolation,
  quadIsolation,
  hamstringIsolation,
  glutes,
  calves,
  lateralDelts,
  rearDelts,
  biceps,
  triceps,
  core,
  conditioning,
}

/// Compound = several joints, heavy, more rest. Accessory = isolation.
enum _Role { compound, accessory, conditioning }

typedef _Slot = (_Pattern, _Role);

const _c = _Role.compound;
const _a = _Role.accessory;

/// Exercises for each pattern. The day variant picks a different one
/// (A uses the first, B the second, …) so days don't repeat.
const _gymExercises = <_Pattern, List<String>>{
  _Pattern.squat: ['squat', 'leg_press'],
  _Pattern.hinge: ['romanian_deadlift', 'deadlift'],
  _Pattern.lunge: ['bulgarian_split_squat', 'lunge'],
  _Pattern.horizontalPush: [
    'bench_press',
    'dumbbell_press',
    'incline_bench_press',
  ],
  _Pattern.verticalPush: ['overhead_press', 'dumbbell_shoulder_press'],
  _Pattern.horizontalPull: ['barbell_row', 'seated_cable_row', 'dumbbell_row'],
  _Pattern.verticalPull: ['lat_pulldown', 'pull_up'],
  _Pattern.chestIsolation: ['dumbbell_fly', 'cable_crossover'],
  _Pattern.quadIsolation: ['leg_extension'],
  _Pattern.hamstringIsolation: ['leg_curl'],
  _Pattern.glutes: ['hip_thrust'],
  _Pattern.calves: ['calf_raise'],
  _Pattern.lateralDelts: ['lateral_raise'],
  _Pattern.rearDelts: ['face_pull'],
  _Pattern.biceps: ['dumbbell_curl', 'hammer_curl', 'barbell_curl'],
  _Pattern.triceps: ['triceps_pushdown', 'skull_crusher'],
  _Pattern.core: ['crunch', 'leg_raise', 'russian_twist'],
  _Pattern.conditioning: ['kettlebell_swing', 'burpee'],
};

/// Without equipment some patterns have no good option: they are skipped.
const _homeExercises = <_Pattern, List<String>>{
  _Pattern.squat: ['bodyweight_squat'],
  _Pattern.hinge: ['glute_bridge'],
  _Pattern.lunge: ['lunge'],
  _Pattern.horizontalPush: ['push_up'],
  _Pattern.verticalPush: ['pike_push_up'],
  _Pattern.horizontalPull: ['superman'],
  _Pattern.verticalPull: ['superman'],
  _Pattern.glutes: ['glute_bridge'],
  _Pattern.calves: ['calf_raise'],
  _Pattern.triceps: ['bench_dips'],
  _Pattern.core: ['crunch', 'leg_raise', 'russian_twist'],
  _Pattern.conditioning: ['burpee', 'mountain_climbers', 'jumping_jacks'],
};

List<_Slot> _slotsFor(DayKind kind, int variant) => switch ((kind, variant)) {
  (DayKind.fullBody, 0) => [
    (_Pattern.squat, _c),
    (_Pattern.horizontalPush, _c),
    (_Pattern.horizontalPull, _c),
    (_Pattern.hinge, _c),
    (_Pattern.lateralDelts, _a),
    (_Pattern.core, _a),
  ],
  (DayKind.fullBody, 1) => [
    (_Pattern.hinge, _c),
    (_Pattern.verticalPush, _c),
    (_Pattern.verticalPull, _c),
    (_Pattern.lunge, _c),
    (_Pattern.biceps, _a),
    (_Pattern.triceps, _a),
  ],
  (DayKind.fullBody, _) => [
    (_Pattern.squat, _c),
    (_Pattern.horizontalPush, _c),
    (_Pattern.horizontalPull, _c),
    (_Pattern.glutes, _a),
    (_Pattern.calves, _a),
    (_Pattern.core, _a),
  ],
  (DayKind.upper, _) => [
    (_Pattern.horizontalPush, _c),
    (_Pattern.horizontalPull, _c),
    (_Pattern.verticalPush, _c),
    (_Pattern.verticalPull, _c),
    (_Pattern.lateralDelts, _a),
    (_Pattern.biceps, _a),
    (_Pattern.triceps, _a),
  ],
  (DayKind.lower, 0) => [
    (_Pattern.squat, _c),
    (_Pattern.hinge, _c),
    (_Pattern.lunge, _c),
    (_Pattern.calves, _a),
    (_Pattern.core, _a),
  ],
  (DayKind.lower, _) => [
    (_Pattern.hinge, _c),
    (_Pattern.squat, _c),
    (_Pattern.glutes, _a),
    (_Pattern.hamstringIsolation, _a),
    (_Pattern.calves, _a),
    (_Pattern.core, _a),
  ],
  (DayKind.push, _) => [
    (_Pattern.horizontalPush, _c),
    (_Pattern.verticalPush, _c),
    (_Pattern.chestIsolation, _a),
    (_Pattern.lateralDelts, _a),
    (_Pattern.triceps, _a),
  ],
  (DayKind.pull, _) => [
    (_Pattern.verticalPull, _c),
    (_Pattern.horizontalPull, _c),
    (_Pattern.rearDelts, _a),
    (_Pattern.biceps, _a),
    (_Pattern.core, _a),
  ],
  (DayKind.legs, _) => [
    (_Pattern.squat, _c),
    (_Pattern.hinge, _c),
    (_Pattern.lunge, _c),
    (_Pattern.quadIsolation, _a),
    (_Pattern.calves, _a),
  ],
};

List<PlannedExercise> _buildDay(
  DayKind kind,
  int variant,
  RoutineRequest request,
) {
  final atHome = request.location == TrainingLocation.home;
  final catalog = atHome ? _homeExercises : _gymExercises;

  final slots = [
    ..._slotsFor(kind, variant),
    // Cutting: a short conditioning finisher burns a few more calories.
    if (request.goal == FitnessGoal.cut)
      (_Pattern.conditioning, _Role.conditioning),
  ];

  final result = <PlannedExercise>[];
  final used = <String>{};
  for (final (pattern, role) in slots) {
    final options = catalog[pattern];
    if (options == null) continue; // no option for this place
    final key = options[variant % options.length];
    if (!used.add(key)) continue; // never the same exercise twice a day
    result.add(_prescription(key, role, request));
  }
  return result;
}

/// Sets, reps and rest for one exercise.
PlannedExercise _prescription(String key, _Role role, RoutineRequest request) {
  final atHome = request.location == TrainingLocation.home;
  final experience = request.experience;

  final sets = switch (role) {
    _Role.compound => experience == ExperienceLevel.advanced ? 4 : 3,
    _Role.accessory => experience == ExperienceLevel.beginner ? 2 : 3,
    _Role.conditioning => 2,
  };

  // Without weights, more reps are needed to make the set hard enough.
  final (repsMin, repsMax) = switch (role) {
    _Role.conditioning => (15, 30),
    _ when atHome => role == _Role.compound ? (10, 20) : (12, 20),
    _Role.accessory => (10, 15),
    _Role.compound => switch (request.goal) {
      // Heavier sets build strength; cutting keeps them to protect muscle.
      FitnessGoal.bulk || FitnessGoal.cut => (6, 10),
      FitnessGoal.recomp || FitnessGoal.maintain => (8, 12),
    },
  };

  final restSeconds = switch (role) {
    _Role.compound => atHome ? 90 : 150,
    _Role.accessory => atHome ? 60 : 75,
    _Role.conditioning => 60,
  };

  return PlannedExercise(
    exerciseKey: key,
    sets: sets,
    repsMin: repsMin,
    repsMax: repsMax,
    restSeconds: restSeconds,
  );
}
