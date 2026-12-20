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

enum Sex { male, female }

/// What the user wants to achieve.
/// - cut: lose fat ("definición").
/// - bulk: gain muscle ("volumen").
/// - recomp: lose fat and gain muscle at the same time, typical of
///   beginners who are "skinny fat" ("gordiflaco").
/// - maintain: keep the current weight.
enum FitnessGoal { cut, bulk, recomp, maintain }

enum ExperienceLevel { beginner, intermediate, advanced }

/// Activity outside the gym (job, commute, daily life).
enum DailyActivity { sitting, onFeet, physicalJob }

enum TrainingLocation { gym, home }

/// When a food was eaten, in the order of the day. Stored as text (by
/// name), so reordering is safe; renaming is not.
enum Meal { breakfast, lunch, snack, dinner }

/// Groups the food catalog in the picker. Not stored (custom foods are
/// always [other]).
enum FoodCategory {
  arepas,
  dishes,
  proteins,
  sides,
  dairyEggs,
  breads,
  fruits,
  sweets,
  drinks,
  other,
}

/// How the sets of an exercise are recorded.
/// - weightReps: weight × reps (most exercises; 0 kg = bodyweight).
/// - time: only a duration (plank, jump rope).
/// - cardio: a duration and, optionally, a distance (treadmill, running).
enum ExerciseTracking { weightReps, time, cardio }

/// Unit shown for gym weights. The database always stores kg.
enum WeightUnit { kg, lb }
