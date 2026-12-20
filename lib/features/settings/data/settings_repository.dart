import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/database/enums.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(appDatabaseProvider)),
);

/// Preferences of this phone, stored in `app_settings` (key → value).
class SettingsRepository {
  SettingsRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  static const _weightUnitKey = 'weight_unit';

  /// Unit for gym weights. kg until the user changes it.
  Stream<WeightUnit> watchWeightUnit() {
    final query = _db.select(_db.appSettings)
      ..where((s) => s.key.equals(_weightUnitKey));
    return query.watchSingleOrNull().map(
      (row) => WeightUnit.values.asNameMap()[row?.value] ?? WeightUnit.kg,
    );
  }

  Future<void> setWeightUnit(WeightUnit unit) {
    return _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: _weightUnitKey,
            value: unit.name,
            updatedAt: Value(_clock().toUtc()),
          ),
        );
  }
}
