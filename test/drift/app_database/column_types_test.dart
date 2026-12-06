import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:dvir/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

/// `migrateAndValidate` passes when an upgraded phone declares a column
/// INTEGER and a fresh install declares it TEXT — it was green on exactly
/// that, the day the schema files were written without
/// `store_date_time_values_as_text`. This compares the declared types
/// themselves, table by table.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<Map<String, String>> columnTypes(AppDatabase database) async {
    final types = <String, String>{};

    for (final table in database.allTables) {
      final columns = await database
          .customSelect('pragma table_info(${table.actualTableName})')
          .get();

      for (final column in columns) {
        types['${table.actualTableName}.${column.read<String>('name')}'] =
            column.read<String>('type');
      }
    }

    return types;
  }

  final verifier = SchemaVerifier(GeneratedHelper());

  for (final version in GeneratedHelper.versions.take(
    GeneratedHelper.versions.length - 1,
  )) {
    test(
      'a phone upgraded from v$version declares what a fresh one does',
      () async {
        final fresh = AppDatabase(NativeDatabase.memory());
        final expected = await columnTypes(fresh);
        await fresh.close();

        final schema = await verifier.schemaAt(version);
        final upgraded = AppDatabase(schema.newConnection());
        final actual = await columnTypes(upgraded);
        await upgraded.close();

        expect(actual, expected);
      },
    );
  }
}
