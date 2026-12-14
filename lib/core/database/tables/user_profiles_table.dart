import 'package:drift/drift.dart';

import '../enums.dart';
import 'sync_columns.dart';

/// The user's data for the calorie calculator and the routine generator.
/// There is a single (non-deleted) row per device.
class UserProfiles extends Table with SyncColumns {
  TextColumn get sex => textEnum<Sex>()();

  /// Year instead of age: the age stays right as years go by.
  IntColumn get birthYear => integer()();
  RealColumn get heightCm => real()();
  TextColumn get goal => textEnum<FitnessGoal>()();
  TextColumn get experience => textEnum<ExperienceLevel>()();
  TextColumn get dailyActivity => textEnum<DailyActivity>()();
  IntColumn get trainingDaysPerWeek => integer()();
  TextColumn get trainingLocation => textEnum<TrainingLocation>()();
}
