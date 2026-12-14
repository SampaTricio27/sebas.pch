import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/app_database.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/features/exercises/data/exercise_repository.dart';

void main() {
  late AppDatabase db;
  late ExerciseRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = ExerciseRepository(db);
  });

  tearDown(() => db.close());

  test('lists the seeded catalog alphabetically', () async {
    final all = await repo.watchAll().first;
    expect(all.length, greaterThan(40));
    final names = all.map((e) => e.name).toList();
    expect(names, [...names]..sort());
  });

  test('creates a custom exercise that appears in the list', () async {
    final created = await repo.createCustom(
      name: '  Remo en TRX  ',
      muscleGroup: MuscleGroup.back,
      equipment: Equipment.other,
    );
    expect(created.name, 'Remo en TRX');
    expect(created.isCustom, isTrue);

    final all = await repo.watchAll().first;
    expect(all.map((e) => e.id), contains(created.id));
  });

  test('rejects an empty name', () {
    expect(
      () => repo.createCustom(
        name: '   ',
        muscleGroup: MuscleGroup.back,
        equipment: Equipment.other,
      ),
      throwsArgumentError,
    );
  });
}
