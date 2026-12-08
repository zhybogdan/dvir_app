// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:dvir/core/database/app_database.dart';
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

  // Only tables are added, so the schema comparison above already proves the
  // shape. What it cannot prove is that the upgrade, which runs with foreign
  // keys off and checks them by hand, leaves an existing household whole — a
  // nested object included, since that is the row a rebuilt `units` would
  // lose first.
  test('migration from v1 to v2 keeps every row of a household', () async {
    const createdAt = '2026-08-10T11:30:00.000';

    final oldUnitsData = <v1.UnitsData>[
      const v1.UnitsData(
        id: 'house',
        type: 'house',
        label: 'Будинок',
        address: 'вул. Садова, 4',
        city: 'Вінниця',
        areaM2: 96.5,
      ),
      const v1.UnitsData(
        id: 'garage',
        parentId: 'house',
        type: 'garage',
        label: 'Гараж',
      ),
    ];
    final expectedNewUnitsData = <v2.UnitsData>[
      const v2.UnitsData(
        id: 'house',
        type: 'house',
        label: 'Будинок',
        address: 'вул. Садова, 4',
        city: 'Вінниця',
        areaM2: 96.5,
      ),
      const v2.UnitsData(
        id: 'garage',
        parentId: 'house',
        type: 'garage',
        label: 'Гараж',
      ),
    ];

    final oldUnitAttributesData = <v1.UnitAttributesData>[
      const v1.UnitAttributesData(
        id: 'year',
        unitId: 'house',
        name: 'Рік побудови',
        value: '1998',
        position: 0,
        createdAt: createdAt,
      ),
    ];
    final expectedNewUnitAttributesData = <v2.UnitAttributesData>[
      const v2.UnitAttributesData(
        id: 'year',
        unitId: 'house',
        name: 'Рік побудови',
        value: '1998',
        position: 0,
        createdAt: createdAt,
      ),
    ];

    final oldDocumentsData = <v1.DocumentsData>[
      const v1.DocumentsData(
        id: 'passport',
        unitId: 'house',
        title: 'Техпаспорт',
        storagePath: 'house/passport.pdf',
        mimeType: 'application/pdf',
        sizeBytes: 204800,
        originalName: 'scan.pdf',
        createdAt: createdAt,
      ),
    ];
    final expectedNewDocumentsData = <v2.DocumentsData>[
      const v2.DocumentsData(
        id: 'passport',
        unitId: 'house',
        title: 'Техпаспорт',
        storagePath: 'house/passport.pdf',
        mimeType: 'application/pdf',
        sizeBytes: 204800,
        originalName: 'scan.pdf',
        createdAt: createdAt,
      ),
    ];

    final oldContactsData = <v1.ContactsData>[
      const v1.ContactsData(
        id: 'electrician',
        unitId: 'garage',
        name: 'Сергій',
        role: 'Електрик',
        phone: '+380671234567',
      ),
    ];
    final expectedNewContactsData = <v2.ContactsData>[
      const v2.ContactsData(
        id: 'electrician',
        unitId: 'garage',
        name: 'Сергій',
        role: 'Електрик',
        phone: '+380671234567',
      ),
    ];

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.units, oldUnitsData);
        batch.insertAll(oldDb.unitAttributes, oldUnitAttributesData);
        batch.insertAll(oldDb.documents, oldDocumentsData);
        batch.insertAll(oldDb.contacts, oldContactsData);
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.units).get(), expectedNewUnitsData);
        expect(
          await newDb.select(newDb.unitAttributes).get(),
          expectedNewUnitAttributesData,
        );
        expect(
          await newDb.select(newDb.documents).get(),
          expectedNewDocumentsData,
        );
        expect(
          await newDb.select(newDb.contacts).get(),
          expectedNewContactsData,
        );
        expect(await newDb.select(newDb.reminders).get(), isEmpty);
        expect(await newDb.select(newDb.reminderLog).get(), isEmpty);
      },
    );
  });
}
