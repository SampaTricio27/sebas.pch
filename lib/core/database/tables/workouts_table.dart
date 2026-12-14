import 'package:drift/drift.dart';

import 'routines_table.dart';
import 'sync_columns.dart';

/// One gym session. `endedAt == null` means the session is still in progress.
@TableIndex(name: 'idx_workouts_started_at', columns: {#startedAt})
class Workouts extends Table with SyncColumns {
  TextColumn get name => text().nullable()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  TextColumn get notes => text().nullable()();

  /// The routine day this workout came from (null = free workout). Added in v3.
  TextColumn get routineDayId => text().nullable().references(
    RoutineDays,
    #id,
    onDelete: KeyAction.setNull,
  )();
}
