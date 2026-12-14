import 'package:drift/drift.dart';

import 'sync_columns.dart';

/// One gym session. `endedAt == null` means the session is still in progress.
@TableIndex(name: 'idx_workouts_started_at', columns: {#startedAt})
class Workouts extends Table with SyncColumns {
  TextColumn get name => text().nullable()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
}
