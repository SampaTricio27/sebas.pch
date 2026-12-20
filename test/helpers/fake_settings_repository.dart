import 'dart:async';

import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/features/settings/data/settings_repository.dart';

/// In-memory stand-in for [SettingsRepository].
class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository({this.weightUnit = WeightUnit.kg});

  WeightUnit weightUnit;
  final _changes = StreamController<WeightUnit>.broadcast();

  @override
  Stream<WeightUnit> watchWeightUnit() async* {
    yield weightUnit;
    yield* _changes.stream;
  }

  @override
  Future<void> setWeightUnit(WeightUnit unit) async {
    weightUnit = unit;
    _changes.add(unit);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
