import 'package:drift/drift.dart';
import 'package:dvir/core/database/app_database.dart';
import 'package:dvir/core/database/local_scope.dart';
import 'package:dvir/features/Reminders/data/reminders_repository.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/domain/reminder_schedule.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:uuid/uuid.dart';

/// The dates an object keeps, on the device (Impl).
class LocalRemindersRepository implements RemindersRepository {
  LocalRemindersRepository(this._database);

  final AppDatabase _database;

  /// Sorted by the database, unlike contacts: dates are kept as ISO text, all
  /// in UTC, and that text sorts in the order of the days it names.
  @override
  Future<List<Reminder>> remindersOf(ScopeRef scope) async {
    final rows =
        await (_database.select(_database.reminders)
              ..where((row) => row.unitId.equals(scope.unitId))
              ..orderBy([
                (row) => OrderingTerm.asc(row.dueOn),
                (row) => OrderingTerm.asc(row.createdAt),
              ]))
            .get();

    return rows.map(_toReminder).toList();
  }

  @override
  Future<void> addReminder({
    required ScopeRef scope,
    required String title,
    required DateTime dueOn,
    int leadDays = Reminder.defaultLeadDays,
    int? repeatMonths,
    String? documentId,
  }) => _database
      .into(_database.reminders)
      .insert(
        RemindersCompanion.insert(
          id: const Uuid().v4(),
          unitId: scope.unitId,
          title: title,
          dueOn: ReminderSchedule.dayOf(dueOn),
          leadDays: Value(leadDays),
          repeatMonths: Value(repeatMonths),
          documentId: Value(documentId),
          createdAt: DateTime.now().toUtc(),
        ),
      );

  /// [Reminder.dueOn] is written as it is: it came out of this table already
  /// a calendar day, or out of `completedOn`, which keeps it one.
  @override
  Future<void> updateReminder(Reminder reminder) =>
      (_database.update(
        _database.reminders,
      )..where((row) => row.id.equals(reminder.id))).write(
        RemindersCompanion(
          title: Value(reminder.title),
          dueOn: Value(reminder.dueOn),
          leadDays: Value(reminder.leadDays),
          repeatMonths: Value(reminder.repeatMonths),
          documentId: Value(reminder.documentId),
          doneAt: Value(reminder.doneAt),
        ),
      );

  @override
  Future<void> deleteReminder(String id) => (_database.delete(
    _database.reminders,
  )..where((row) => row.id.equals(id))).go();

  Reminder _toReminder(ReminderRow row) => Reminder(
    id: row.id,
    title: row.title,
    dueOn: row.dueOn,
    leadDays: row.leadDays,
    repeatMonths: row.repeatMonths,
    documentId: row.documentId,
    doneAt: row.doneAt,
  );
}
