// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:gym_app/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  // Users already have workouts on their phones: updating the app must
  // never lose them.
  test('migration from v1 to v2 keeps existing workouts', () async {
    // Schema snapshots see the raw stored value: ISO-8601 text.
    const date = '2026-12-01T18:00:00.000Z';
    const end = '2026-12-01T19:00:00.000Z';
    final oldWorkouts = [
      v1.WorkoutsData(
        id: 'w1',
        createdAt: date,
        updatedAt: date,
        name: 'Pierna',
        startedAt: date,
        endedAt: end,
      ),
    ];
    final expectedWorkouts = [
      v2.WorkoutsData(
        id: 'w1',
        createdAt: date,
        updatedAt: date,
        name: 'Pierna',
        startedAt: date,
        endedAt: end,
      ),
    ];

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.workouts, oldWorkouts);
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.workouts).get(), expectedWorkouts);
        expect(await newDb.select(newDb.userProfiles).get(), isEmpty);
      },
    );
  });
}
