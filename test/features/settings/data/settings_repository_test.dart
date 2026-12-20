import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/app_database.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/features/settings/data/settings_repository.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = SettingsRepository(db);
  });

  tearDown(() => db.close());

  test('weight unit is kg by default and can be changed', () async {
    expect(await repo.watchWeightUnit().first, WeightUnit.kg);

    await repo.setWeightUnit(WeightUnit.lb);
    expect(await repo.watchWeightUnit().first, WeightUnit.lb);

    // Saving again updates the same row instead of adding another.
    await repo.setWeightUnit(WeightUnit.kg);
    expect(await repo.watchWeightUnit().first, WeightUnit.kg);
    expect(await db.select(db.appSettings).get(), hasLength(1));
  });
}
