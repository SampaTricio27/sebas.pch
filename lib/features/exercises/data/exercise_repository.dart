import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/database/enums.dart';

final exerciseRepositoryProvider = Provider<ExerciseRepository>(
  (ref) => ExerciseRepository(ref.watch(appDatabaseProvider)),
);

/// The exercise catalog: seeded exercises plus the user's own.
class ExerciseRepository {
  ExerciseRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// All exercises, alphabetically. The list is small (dozens of rows),
  /// so searching and grouping happen in memory in the UI.
  Stream<List<Exercise>> watchAll() {
    return (_db.select(_db.exercises)
          ..where((e) => e.deletedAt.isNull())
          ..orderBy([(e) => OrderingTerm.asc(e.name)]))
        .watch();
  }

  /// Creates an exercise that is not in the catalog.
  Future<Exercise> createCustom({
    required String name,
    required MuscleGroup muscleGroup,
    required Equipment equipment,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'must not be empty');
    }
    final now = _clock().toUtc();
    return _db
        .into(_db.exercises)
        .insertReturning(
          ExercisesCompanion.insert(
            name: trimmed,
            muscleGroup: muscleGroup,
            equipment: equipment,
            isCustom: const Value(true),
            // Cardio is recorded by time and distance, the rest by weight.
            tracking: Value(
              muscleGroup == MuscleGroup.cardio
                  ? ExerciseTracking.cardio
                  : ExerciseTracking.weightReps,
            ),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }
}
