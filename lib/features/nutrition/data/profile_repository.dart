import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/database/enums.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(appDatabaseProvider)),
);

/// The profile plus the latest body weight.
class ProfileSnapshot {
  const ProfileSnapshot({required this.profile, required this.weightKg});

  final UserProfile profile;
  final double? weightKg;

  int ageAt(DateTime now) => now.year - profile.birthYear;
}

/// What the questionnaire collects.
class ProfileInput {
  const ProfileInput({
    required this.sex,
    required this.birthYear,
    required this.heightCm,
    required this.weightKg,
    required this.goal,
    required this.experience,
    required this.dailyActivity,
    required this.trainingDaysPerWeek,
    required this.trainingLocation,
  });

  final Sex sex;
  final int birthYear;
  final double heightCm;
  final double weightKg;
  final FitnessGoal goal;
  final ExperienceLevel experience;
  final DailyActivity dailyActivity;
  final int trainingDaysPerWeek;
  final TrainingLocation trainingLocation;
}

class ProfileRepository {
  ProfileRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  DateTime _now() => _clock().toUtc();

  /// The profile with the latest weight, or null if there is no profile yet.
  /// One query with a sub-select; it watches both tables.
  Stream<ProfileSnapshot?> watchProfile() {
    const sql = '''
      SELECT p.*,
             (SELECT b.weight_kg FROM body_weight_entries b
              WHERE b.deleted_at IS NULL
              ORDER BY b.measured_at DESC LIMIT 1) AS latest_weight_kg
      FROM user_profiles p
      WHERE p.deleted_at IS NULL
      ORDER BY p.created_at
      LIMIT 1
    ''';
    return _db
        .customSelect(sql, readsFrom: {_db.userProfiles, _db.bodyWeightEntries})
        .watch()
        .map((rows) {
          if (rows.isEmpty) return null;
          final row = rows.single;
          return ProfileSnapshot(
            // Let Drift turn the raw columns into a UserProfile.
            profile: _db.userProfiles.map(row.data),
            weightKg: row.readNullable<double>('latest_weight_kg'),
          );
        });
  }

  /// Creates the profile or updates the existing one. If the weight changed,
  /// it is added to the weight history.
  Future<void> saveProfile(ProfileInput input) {
    return _db.transaction(() async {
      final now = _now();
      final existing =
          await (_db.select(_db.userProfiles)
                ..where((p) => p.deletedAt.isNull())
                ..limit(1))
              .getSingleOrNull();

      final values = UserProfilesCompanion(
        sex: Value(input.sex),
        birthYear: Value(input.birthYear),
        heightCm: Value(input.heightCm),
        goal: Value(input.goal),
        experience: Value(input.experience),
        dailyActivity: Value(input.dailyActivity),
        trainingDaysPerWeek: Value(input.trainingDaysPerWeek),
        trainingLocation: Value(input.trainingLocation),
        updatedAt: Value(now),
      );

      if (existing == null) {
        await _db
            .into(_db.userProfiles)
            .insert(values.copyWith(createdAt: Value(now)));
      } else {
        await (_db.update(
          _db.userProfiles,
        )..where((p) => p.id.equals(existing.id))).write(values);
      }

      final latest = await _latestWeight();
      if (latest == null || latest.weightKg != input.weightKg) {
        await _insertWeight(input.weightKg, now);
      }
    });
  }

  /// Adds a new body weight measurement.
  Future<void> logWeight(double weightKg) {
    if (weightKg <= 0) {
      throw ArgumentError.value(weightKg, 'weightKg', 'must be > 0');
    }
    return _insertWeight(weightKg, _now());
  }

  /// Weight history, oldest first (ready for a chart).
  Stream<List<BodyWeightEntry>> watchWeightHistory() {
    return (_db.select(_db.bodyWeightEntries)
          ..where((b) => b.deletedAt.isNull())
          ..orderBy([(b) => OrderingTerm.asc(b.measuredAt)]))
        .watch();
  }

  Future<BodyWeightEntry?> _latestWeight() {
    return (_db.select(_db.bodyWeightEntries)
          ..where((b) => b.deletedAt.isNull())
          ..orderBy([(b) => OrderingTerm.desc(b.measuredAt)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<void> _insertWeight(double weightKg, DateTime at) {
    return _db
        .into(_db.bodyWeightEntries)
        .insert(
          BodyWeightEntriesCompanion.insert(
            measuredAt: at,
            weightKg: weightKg,
            createdAt: Value(at),
            updatedAt: Value(at),
          ),
        );
  }
}
