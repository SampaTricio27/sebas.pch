import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/profile_repository.dart';
import '../domain/nutrition_calculator.dart';

/// The profile with the latest weight (null = no profile yet).
final profileProvider = StreamProvider<ProfileSnapshot?>(
  (ref) => ref.watch(profileRepositoryProvider).watchProfile(),
);

/// The plan is *derived* from the profile: when the profile or the weight
/// changes, the plan is recalculated automatically. Null = not enough data.
final nutritionPlanProvider = Provider<AsyncValue<NutritionPlan?>>((ref) {
  return ref.watch(profileProvider).whenData((snapshot) {
    final weight = snapshot?.weightKg;
    if (snapshot == null || weight == null) return null;
    final profile = snapshot.profile;
    return calculateNutritionPlan(
      NutritionInput(
        sex: profile.sex,
        age: snapshot.ageAt(DateTime.now()),
        heightCm: profile.heightCm,
        weightKg: weight,
        dailyActivity: profile.dailyActivity,
        trainingDaysPerWeek: profile.trainingDaysPerWeek,
        goal: profile.goal,
      ),
    );
  });
});
