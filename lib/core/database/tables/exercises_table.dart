import 'package:drift/drift.dart';

import '../enums.dart';
import 'sync_columns.dart';

/// Exercise catalog: seeded defaults plus the ones the user creates.
class Exercises extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get muscleGroup => textEnum<MuscleGroup>()();
  TextColumn get equipment => textEnum<Equipment>()();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();

  /// How its sets are recorded (v5). Existing rows default to weight × reps.
  TextColumn get tracking => textEnum<ExerciseTracking>().withDefault(
    Constant(ExerciseTracking.weightReps.name),
  )();
}
