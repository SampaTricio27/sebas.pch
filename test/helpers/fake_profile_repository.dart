import 'dart:async';

import 'package:gym_app/core/database/app_database.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/features/nutrition/data/profile_repository.dart';

UserProfile fakeProfile({
  FitnessGoal goal = FitnessGoal.recomp,
  int birthYear = 1996,
}) {
  final date = DateTime.utc(2026);
  return UserProfile(
    id: 'p1',
    createdAt: date,
    updatedAt: date,
    sex: Sex.male,
    birthYear: birthYear,
    heightCm: 175,
    goal: goal,
    experience: ExperienceLevel.beginner,
    dailyActivity: DailyActivity.sitting,
    trainingDaysPerWeek: 3,
    trainingLocation: TrainingLocation.gym,
  );
}

/// In-memory stand-in for [ProfileRepository].
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository([this._snapshot, this.weightHistory = const []]);

  /// Data for the body weight chart.
  final List<BodyWeightEntry> weightHistory;

  @override
  Stream<List<BodyWeightEntry>> watchWeightHistory() =>
      Stream.value(weightHistory);

  /// A repository that already has a profile (the usual case in tests).
  factory FakeProfileRepository.withProfile({
    FitnessGoal goal = FitnessGoal.recomp,
    double weightKg = 75,
    List<BodyWeightEntry> weightHistory = const [],
  }) => FakeProfileRepository(
    ProfileSnapshot(
      profile: fakeProfile(goal: goal),
      weightKg: weightKg,
    ),
    weightHistory,
  );

  ProfileSnapshot? _snapshot;
  final _changes = StreamController<ProfileSnapshot?>.broadcast();
  final savedInputs = <ProfileInput>[];
  final loggedWeights = <double>[];

  ProfileSnapshot? get snapshot => _snapshot;

  @override
  Stream<ProfileSnapshot?> watchProfile() async* {
    yield _snapshot;
    yield* _changes.stream;
  }

  @override
  Future<void> saveProfile(ProfileInput input) async {
    savedInputs.add(input);
    _snapshot = ProfileSnapshot(
      profile: fakeProfile(goal: input.goal, birthYear: input.birthYear)
          .copyWith(
            sex: input.sex,
            heightCm: input.heightCm,
            experience: input.experience,
            dailyActivity: input.dailyActivity,
            trainingDaysPerWeek: input.trainingDaysPerWeek,
            trainingLocation: input.trainingLocation,
          ),
      weightKg: input.weightKg,
    );
    _changes.add(_snapshot);
  }

  @override
  Future<void> logWeight(double weightKg) async {
    loggedWeights.add(weightKg);
    final current = _snapshot;
    if (current == null) return;
    _snapshot = ProfileSnapshot(profile: current.profile, weightKg: weightKg);
    _changes.add(_snapshot);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Ready-made snapshots for special cases.
abstract final class ProfileSnapshotBuilder {
  /// A 16-year-old.
  static ProfileSnapshot teen({FitnessGoal goal = FitnessGoal.cut}) =>
      ProfileSnapshot(
        profile: fakeProfile(goal: goal, birthYear: DateTime.now().year - 16),
        weightKg: 60,
      );
}
