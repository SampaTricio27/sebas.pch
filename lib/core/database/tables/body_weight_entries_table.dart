// Drift's check() constraints reference the column itself; this is expected.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import 'sync_columns.dart';

/// Body weight history. The current weight is the latest entry.
@TableIndex(name: 'idx_body_weight_measured_at', columns: {#measuredAt})
class BodyWeightEntries extends Table with SyncColumns {
  DateTimeColumn get measuredAt => dateTime()();
  RealColumn get weightKg => real().check(weightKg.isBiggerThanValue(0))();
}
