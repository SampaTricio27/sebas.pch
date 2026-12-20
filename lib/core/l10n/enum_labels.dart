import '../../l10n/app_localizations.dart';
import '../../features/routines/domain/routine_generator.dart';
import '../database/enums.dart';

/// Spanish names for the enums stored in the database.
/// The database keeps the English value; the UI always shows these labels.
extension MuscleGroupLabel on MuscleGroup {
  String label(AppLocalizations l10n) => switch (this) {
    MuscleGroup.chest => l10n.muscleChest,
    MuscleGroup.back => l10n.muscleBack,
    MuscleGroup.shoulders => l10n.muscleShoulders,
    MuscleGroup.biceps => l10n.muscleBiceps,
    MuscleGroup.triceps => l10n.muscleTriceps,
    MuscleGroup.forearms => l10n.muscleForearms,
    MuscleGroup.quadriceps => l10n.muscleQuadriceps,
    MuscleGroup.hamstrings => l10n.muscleHamstrings,
    MuscleGroup.glutes => l10n.muscleGlutes,
    MuscleGroup.calves => l10n.muscleCalves,
    MuscleGroup.abs => l10n.muscleAbs,
    MuscleGroup.fullBody => l10n.muscleFullBody,
    MuscleGroup.cardio => l10n.muscleCardio,
  };
}

extension EquipmentLabel on Equipment {
  String label(AppLocalizations l10n) => switch (this) {
    Equipment.barbell => l10n.equipmentBarbell,
    Equipment.dumbbell => l10n.equipmentDumbbell,
    Equipment.machine => l10n.equipmentMachine,
    Equipment.cable => l10n.equipmentCable,
    Equipment.kettlebell => l10n.equipmentKettlebell,
    Equipment.band => l10n.equipmentBand,
    Equipment.bodyweight => l10n.equipmentBodyweight,
    Equipment.other => l10n.equipmentOther,
  };
}

extension FitnessGoalLabel on FitnessGoal {
  String label(AppLocalizations l10n) => switch (this) {
    FitnessGoal.cut => l10n.goalCut,
    FitnessGoal.bulk => l10n.goalBulk,
    FitnessGoal.recomp => l10n.goalRecomp,
    FitnessGoal.maintain => l10n.goalMaintain,
  };

  String description(AppLocalizations l10n) => switch (this) {
    FitnessGoal.cut => l10n.goalCutDescription,
    FitnessGoal.bulk => l10n.goalBulkDescription,
    FitnessGoal.recomp => l10n.goalRecompDescription,
    FitnessGoal.maintain => l10n.goalMaintainDescription,
  };
}

extension SexLabel on Sex {
  String label(AppLocalizations l10n) => switch (this) {
    Sex.male => l10n.sexMale,
    Sex.female => l10n.sexFemale,
  };
}

extension ExperienceLevelLabel on ExperienceLevel {
  String label(AppLocalizations l10n) => switch (this) {
    ExperienceLevel.beginner => l10n.experienceBeginner,
    ExperienceLevel.intermediate => l10n.experienceIntermediate,
    ExperienceLevel.advanced => l10n.experienceAdvanced,
  };
}

extension DailyActivityLabel on DailyActivity {
  String label(AppLocalizations l10n) => switch (this) {
    DailyActivity.sitting => l10n.dailySitting,
    DailyActivity.onFeet => l10n.dailyOnFeet,
    DailyActivity.physicalJob => l10n.dailyPhysicalJob,
  };

  String description(AppLocalizations l10n) => switch (this) {
    DailyActivity.sitting => l10n.dailySittingDescription,
    DailyActivity.onFeet => l10n.dailyOnFeetDescription,
    DailyActivity.physicalJob => l10n.dailyPhysicalJobDescription,
  };
}

extension TrainingLocationLabel on TrainingLocation {
  String label(AppLocalizations l10n) => switch (this) {
    TrainingLocation.gym => l10n.locationGym,
    TrainingLocation.home => l10n.locationHome,
  };
}

extension DayKindLabel on DayKind {
  String label(AppLocalizations l10n) => switch (this) {
    DayKind.fullBody => l10n.dayKindFullBody,
    DayKind.upper => l10n.dayKindUpper,
    DayKind.lower => l10n.dayKindLower,
    DayKind.push => l10n.dayKindPush,
    DayKind.pull => l10n.dayKindPull,
    DayKind.legs => l10n.dayKindLegs,
  };
}

extension MealLabel on Meal {
  String label(AppLocalizations l10n) => switch (this) {
    Meal.breakfast => l10n.mealBreakfast,
    Meal.lunch => l10n.mealLunch,
    Meal.dinner => l10n.mealDinner,
    Meal.snack => l10n.mealSnack,
  };
}

extension FoodCategoryLabel on FoodCategory {
  String label(AppLocalizations l10n) => switch (this) {
    FoodCategory.arepas => l10n.foodCategoryArepas,
    FoodCategory.dishes => l10n.foodCategoryDishes,
    FoodCategory.proteins => l10n.foodCategoryProteins,
    FoodCategory.sides => l10n.foodCategorySides,
    FoodCategory.dairyEggs => l10n.foodCategoryDairyEggs,
    FoodCategory.breads => l10n.foodCategoryBreads,
    FoodCategory.fruits => l10n.foodCategoryFruits,
    FoodCategory.sweets => l10n.foodCategorySweets,
    FoodCategory.drinks => l10n.foodCategoryDrinks,
    FoodCategory.other => l10n.foodCategoryOther,
  };
}

extension WeightUnitLabel on WeightUnit {
  String label(AppLocalizations l10n) => switch (this) {
    WeightUnit.kg => l10n.unitKg,
    WeightUnit.lb => l10n.unitLb,
  };
}
