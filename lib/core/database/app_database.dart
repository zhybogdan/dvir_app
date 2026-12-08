import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:dvir/core/database/app_database.steps.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

// Every row class is suffixed `Row`. Drift would otherwise name them `Unit`,
// `Document` and `Contact`, each of which is already a domain model, and the
// collision only surfaces in the repository that has to import both.
//
// Lengths are literals rather than `FieldLength`, where the same numbers live
// for the forms: drift's generator cannot resolve a constant from another
// library and, instead of failing, emits a check with no limit at all. The
// boundary tests are what hold the two definitions together.
//
// What the cloud tables carry and these do not is the multi-tenant half —
// `community_id`, `uploaded_by`, invite codes, membership. A local database has
// one user, so there is nobody to scope a row to. Columns nothing reads are left
// out on the same grounds the domain models leave them out: `category` on
// documents and contacts, `email` on contacts, `building` / `entrance` /
// `floor` on units.

/// An object a household keeps, and the ones nested inside it.
@DataClassName('UnitRow')
@TableIndex(name: 'units_parent', columns: {#parentId})
class Units extends Table {
  TextColumn get id => text()();
  TextColumn get parentId =>
      text().nullable().references(Units, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => text()();
  TextColumn get label => text().withLength(max: 120)();
  TextColumn get address => text().withLength(max: 200).nullable()();
  TextColumn get city => text().withLength(max: 80).nullable()();
  RealColumn get areaM2 => real().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One free-form fact about an object — "Year built: 1998".
///
/// `createdAt` earns its place as the tiebreaker: the list reads by [position]
/// first, and two attributes added without reordering share one.
@DataClassName('UnitAttributeRow')
@TableIndex(name: 'unit_attributes_unit', columns: {#unitId, #position})
class UnitAttributes extends Table {
  TextColumn get id => text()();
  TextColumn get unitId =>
      text().references(Units, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(max: 60)();
  TextColumn get value => text().withLength(max: 200)();
  IntColumn get position => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A file kept against an object — a scan of the property passport, a contract.
///
/// [storagePath] keeps its cloud name although it now points inside the app's
/// own directory: the row knowing where its file is, rather than deriving it,
/// is what made a layout change a data migration instead of a broken list.
@DataClassName('DocumentRow')
@TableIndex(name: 'documents_unit', columns: {#unitId, #createdAt})
class Documents extends Table {
  TextColumn get id => text()();
  TextColumn get unitId =>
      text().references(Units, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withLength(max: 120)();
  TextColumn get storagePath => text()();
  TextColumn get mimeType => text().nullable()();
  IntColumn get sizeBytes => integer().nullable()();
  TextColumn get originalName => text().withLength(max: 260).nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One telephone number the object keeps — "Serhii, the electrician".
@DataClassName('ContactRow')
@TableIndex(name: 'contacts_unit', columns: {#unitId, #name})
class Contacts extends Table {
  TextColumn get id => text()();
  TextColumn get unitId =>
      text().references(Units, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(max: 120)();
  TextColumn get role => text().withLength(max: 80).nullable()();
  TextColumn get phone => text().withLength(max: 32).nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A date the object has to be reminded of — insurance renewal, a boiler
/// service, the end of a warranty.
///
/// A table of its own rather than a date on documents or attributes: one
/// document can carry several dates, and "change the filter" has no document
/// at all. [documentId] is set null rather than cascaded, because deleting the
/// scan of a policy does not make the policy expire on another day.
///
/// [repeatMonths] is null for a one-off; "every two years" is 24. [dueOn] is a
/// calendar day kept as UTC midnight: dates read back in UTC, so a local
/// midnight in Kyiv would come back as 22:00 the day before. [doneAt] is set
/// only on a one-off — a repeating one moves [dueOn] forward instead.
/// [pausedAt] takes it out of what is due without losing its date.
@DataClassName('ReminderRow')
@TableIndex(name: 'reminders_unit', columns: {#unitId, #dueOn})
class Reminders extends Table {
  TextColumn get id => text()();
  TextColumn get unitId =>
      text().references(Units, #id, onDelete: KeyAction.cascade)();
  TextColumn get documentId => text().nullable().references(
    Documents,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get title => text().withLength(max: 120)();
  DateTimeColumn get dueOn => dateTime()();
  IntColumn get repeatMonths => integer().nullable()();
  IntColumn get leadDays => integer().withDefault(const Constant(30))();
  DateTimeColumn get doneAt => dateTime().nullable()();
  DateTimeColumn get pausedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Each time a reminder was done or skipped — the history a household shows
/// the next owner, or the boiler engineer asking when it was last serviced.
///
/// [dueOn] is the date that was closed, not the day of the press ([at]): it
/// is what «Скасувати» puts back on the reminder, which is why undoing is
/// deleting the row rather than adding an opposite one.
@DataClassName('ReminderLogRow')
@TableIndex(name: 'reminder_log_reminder', columns: {#reminderId, #at})
class ReminderLog extends Table {
  TextColumn get id => text()();
  TextColumn get reminderId =>
      text().references(Reminders, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => text()();
  DateTimeColumn get dueOn => dateTime()();
  DateTimeColumn get at => dateTime()();
  TextColumn get note => text().withLength(max: 500).nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The household's own database.
///
/// Built to be handed an executor rather than opening one itself, so a test can
/// pass an in-memory database and get the real schema without touching the
/// disk. [AppDatabase.onDevice] is what the app uses.
@DriftDatabase(
  tables: [Units, UnitAttributes, Documents, Contacts, Reminders, ReminderLog],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.onDevice() : super(_openOnDevice());

  /// What is on people's phones; an update that cannot open the file loses the
  /// whole record. Raising it, in this order:
  ///
  /// 1. Change the tables and add one here. A new table or a nullable column is
  ///    safe; renaming or dropping a column rebuilds the table, so prefer
  ///    leaving the old one unread.
  /// 2. `fvm dart run drift_dev make-migrations` — writes the next schema file
  ///    under `drift_schemas/`, `app_database.steps.dart` and a test under
  ///    `test/drift/`.
  /// 3. Replace the `steps:` placeholder in [migration] with the generated
  ///    `migrationSteps(...)`, keeping every earlier step: a phone may skip
  ///    versions.
  /// 4. Give the generated test real rows; the schema comparison proves the
  ///    shape, not that nothing was lost.
  /// 5. A new table goes into `backupTables`. Older copies are upgraded on
  ///    restore by these same steps.
  /// 6. Install over the previous release on a phone with data, not fresh.
  ///
  /// A schema file under `drift_schemas/` that has shipped is never edited.
  @override
  int get schemaVersion => 2;

  /// Dates as ISO-8601 text rather than drift's default unix integers.
  ///
  /// Costs a few bytes a row and buys two things: the file stays readable when
  /// something goes wrong, and the values already look like what Postgres
  /// returns for a `timestamptz`, so the day these rows are uploaded there is
  /// no conversion to get wrong.
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);

  /// SQLite ignores foreign keys unless each connection asks for them, so every
  /// `references` above would be documentation and nothing more without this. It
  /// has to run per connection, which is what `beforeOpen` is for.
  ///
  /// Upgrades run with the keys off. SQLite changes a column by building the
  /// table anew and dropping the old one, and dropping `units` with the keys on
  /// would cascade through every document, contact and fact it holds. The
  /// pragma is a no-op inside a transaction, so it is set before one is opened,
  /// and `beforeOpen` turns the keys back on afterwards. What the keys would
  /// have caught is checked by hand instead, before the commit: a migration
  /// that leaves a dangling row rolls back whole rather than reaching a phone.
  ///
  /// The steps come from `drift_dev make-migrations` — see [schemaVersion].
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      await customStatement('PRAGMA foreign_keys = OFF');

      await transaction(() async {
        await migrator.runMigrationSteps(
          from: from,
          to: to,
          steps: migrationSteps(
            // The index is a step of its own: `createTable` does not bring the
            // table's `@TableIndex` with it.
            from1To2: (m, schema) async {
              await m.createTable(schema.reminders);
              await m.createIndex(schema.remindersUnit);
              await m.createTable(schema.reminderLog);
              await m.createIndex(schema.reminderLogReminder);
            },
          ),
        );

        final dangling = await customSelect('PRAGMA foreign_key_check').get();
        if (dangling.isNotEmpty) {
          throw StateError(
            'Migration $from → $to left rows pointing at nothing: '
            '${dangling.map((row) => row.data).toList()}',
          );
        }
      });
    },
    beforeOpen: (details) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

/// The file the app keeps its database in.
///
/// Lazy because the documents directory is an async lookup and the constructor
/// is not, and on a background isolate so a slow query cannot hold up a frame.
LazyDatabase _openOnDevice() => LazyDatabase(() async {
  final directory = await getApplicationDocumentsDirectory();

  return NativeDatabase.createInBackground(
    File(p.join(directory.path, 'dvir.sqlite')),
  );
});
