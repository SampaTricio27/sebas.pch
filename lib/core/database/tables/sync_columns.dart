import 'package:drift/drift.dart';

import '../../utils/id_generator.dart';

/// Columns shared by every table that will be synced with Supabase later.
///
/// - [id]: UUID generated on the phone (works offline, no collisions).
/// - [updatedAt]: lets the sync know which rows changed since last time.
/// - [deletedAt]: soft delete. The row stays so the deletion can be synced;
///   queries must filter `deletedAt IS NULL`.
mixin SyncColumns on Table {
  TextColumn get id => text().clientDefault(newId)();
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();
  DateTimeColumn get updatedAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
