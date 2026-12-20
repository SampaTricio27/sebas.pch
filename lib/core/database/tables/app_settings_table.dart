import 'package:drift/drift.dart';

/// Preferences of this phone as key → value (e.g. 'weight_unit' → 'lb').
/// A key-value table lets us add preferences without new migrations.
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
