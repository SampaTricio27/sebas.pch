/// Stored in the database by name (e.g. 'chest'), so the order of the
/// values can change safely. Never rename a value without a migration.
enum MuscleGroup {
  chest,
  back,
  shoulders,
  biceps,
  triceps,
  forearms,
  quadriceps,
  hamstrings,
  glutes,
  calves,
  abs,
  fullBody,
  cardio,
}

enum Equipment {
  barbell,
  dumbbell,
  machine,
  cable,
  kettlebell,
  band,
  bodyweight,
  other,
}
