import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/app_database.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/features/nutrition/data/profile_repository.dart';

ProfileInput profileInput({
  double weightKg = 80,
  FitnessGoal goal = FitnessGoal.recomp,
}) => ProfileInput(
  sex: Sex.male,
  birthYear: 2000,
  heightCm: 175,
  weightKg: weightKg,
  goal: goal,
  experience: ExperienceLevel.beginner,
  dailyActivity: DailyActivity.sitting,
  trainingDaysPerWeek: 3,
  trainingLocation: TrainingLocation.gym,
);

void main() {
  late AppDatabase db;
  late ProfileRepository repo;
  late DateTime now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 14, 12);
    repo = ProfileRepository(db, clock: () => now);
  });

  tearDown(() => db.close());

  test('no profile at first', () async {
    expect(await repo.watchProfile().first, isNull);
  });

  test('saving creates the profile and the first weight', () async {
    await repo.saveProfile(profileInput());

    final snapshot = (await repo.watchProfile().first)!;
    expect(snapshot.profile.goal, FitnessGoal.recomp);
    expect(snapshot.weightKg, 80);
    expect(snapshot.ageAt(DateTime(2026)), 26);
  });

  test('saving again updates the same row', () async {
    await repo.saveProfile(profileInput());
    now = now.add(const Duration(days: 1));
    await repo.saveProfile(profileInput(goal: FitnessGoal.cut));

    expect(await db.select(db.userProfiles).get(), hasLength(1));
    final snapshot = (await repo.watchProfile().first)!;
    expect(snapshot.profile.goal, FitnessGoal.cut);
    // Same weight: no duplicate entry in the history.
    expect(await repo.watchWeightHistory().first, hasLength(1));
  });

  test('new weights build a history; the latest is the current one', () async {
    await repo.saveProfile(profileInput());
    now = now.add(const Duration(days: 7));
    await repo.logWeight(79.2);
    now = now.add(const Duration(days: 7));
    await repo.logWeight(78.5);

    final history = await repo.watchWeightHistory().first;
    expect(history.map((e) => e.weightKg), [80, 79.2, 78.5]);
    expect((await repo.watchProfile().first)!.weightKg, 78.5);
  });

  test('rejects impossible weights', () {
    expect(() => repo.logWeight(0), throwsArgumentError);
  });
}
