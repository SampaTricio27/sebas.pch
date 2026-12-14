import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Generates a random UUID v4. Used as primary key for every row created on
/// the phone, so two offline devices never produce the same id.
String newId() => _uuid.v4();

/// Generates a deterministic UUID v5 from [key]. The same key always yields
/// the same id on every device, which keeps seeded data (default exercises)
/// from being duplicated when syncing.
String stableId(String key) => _uuid.v5(Namespace.url.value, 'gymapp/$key');
