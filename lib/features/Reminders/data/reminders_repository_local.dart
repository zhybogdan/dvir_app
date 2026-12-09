import 'package:drift/drift.dart';
import 'package:dvir/core/database/app_database.dart';
import 'package:dvir/core/database/local_scope.dart';
import 'package:dvir/features/Reminders/data/reminders_repository.dart';
import 'package:dvir/features/Reminders/domain/models/object_reminder.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/domain/models/reminder_log_entry.dart';
import 'package:dvir/features/Reminders/domain/reminder_schedule.dart';
import 'package:dvir/features/Reminders/domain/types/reminder_log_kind.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:uuid/uuid.dart';

/// The dates an object keeps, on the device (Impl).
class LocalRemindersRepository implements RemindersRepository {
  LocalRemindersRepository(this._database);

  final AppDatabase _database;

  /// Sorted by the database, unlike contacts: dates are kept as ISO text, all
  /// in UTC, and that text sorts in the order of the days it names.
  @override
  Future<List<Reminder>> remindersOf(ScopeRef scope) => _read(
    (row) => row.unitId.equals(scope.unitId),
    orderBy: [
      (row) => OrderingTerm.asc(row.dueOn),
      (row) => OrderingTerm.asc(row.createdAt),
    ],
  );

  /// Every object on the device is the owner's, so nothing narrows this to a
  /// scope: the joins are only there to name the object and what it is in.
  /// Only the object directly above: a room in a house on a plot reads as
  /// «Будинок › Котельня», which tells two houses apart; the plot would make
  /// every row longer to tell apart two plots that hold the same names.
  @override
  Future<List<ObjectReminder>> openReminders() async {
    final units = _database.units;
    final parents = _database.alias(_database.units, 'parent');
    final (query, lastDoneAt) = _select(
      (row) => row.doneAt.isNull() & row.pausedAt.isNull(),
      orderBy: [
        (row) => OrderingTerm.asc(row.dueOn),
        (row) => OrderingTerm.asc(row.createdAt),
      ],
    );
    query.join([
      innerJoin(units, units.id.equalsExp(_database.reminders.unitId)),
      leftOuterJoin(parents, parents.id.equalsExp(units.parentId)),
    ]);

    final rows = await query.get();

    return [
      for (final row in rows)
        ObjectReminder(
          scope: ScopeRef.unit(row.readTable(units).id),
          objectLabel: row.readTable(units).label,
          parentLabel: row.readTableOrNull(parents)?.label,
          reminder: _fromRow(row, lastDoneAt),
        ),
    ];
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
  /// a calendar day, or out of `ReminderSchedule`, which keeps it one.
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
        ),
      );

  @override
  Future<Reminder> completeReminder(String id, DateTime now) =>
      _close(id, now, ReminderLogKind.done, (one) => one.completedOn(now));

  @override
  Future<Reminder> skipReminder(String id, DateTime now) =>
      _close(id, now, ReminderLogKind.skipped, (one) => one.skippedOn(now));

  @override
  Future<Reminder> undoLastLog(String reminderId) =>
      _database.transaction(() async {
        final reminder = await _reminderById(reminderId);
        final last = await _lastLogOf(reminderId);
        if (last == null) {
          throw StateError('Reminder $reminderId has no history to undo.');
        }

        await _writeState(reminder.copyWith(dueOn: last.dueOn, doneAt: null));
        await (_database.delete(
          _database.reminderLog,
        )..where((row) => row.id.equals(last.id))).go();

        return _reminderById(reminderId);
      });

  @override
  Future<Reminder> pauseReminder(String id, DateTime now) =>
      _change(id, (one) => one.pausedOn(now));

  @override
  Future<Reminder> resumeReminder(String id, DateTime now) =>
      _change(id, (one) => one.resumedOn(now));

  /// Sorted on [ReminderLog.at] like the reminders on their dates: ISO text in
  /// UTC sorts in time order.
  @override
  Future<List<ReminderLogEntry>> logOf(String reminderId) async {
    final rows =
        await (_database.select(_database.reminderLog)
              ..where((row) => row.reminderId.equals(reminderId))
              ..orderBy([(row) => OrderingTerm.desc(row.at)]))
            .get();

    return rows.map(_toLogEntry).toList();
  }

  @override
  Future<void> setLogNote(String logId, String? note) {
    final trimmed = note?.trim();

    return (_database.update(
      _database.reminderLog,
    )..where((row) => row.id.equals(logId))).write(
      ReminderLogCompanion(
        note: Value(trimmed == null || trimmed.isEmpty ? null : trimmed),
      ),
    );
  }

  /// Read inside the transaction rather than taken from the caller: a list
  /// loaded before the press may already be a period behind, and moving a
  /// stale date on would skip a real one.
  Future<Reminder> _close(
    String id,
    DateTime now,
    ReminderLogKind kind,
    Reminder Function(Reminder) move,
  ) => _database.transaction(() async {
    final reminder = await _reminderById(id);
    final moved = move(reminder);

    await _database
        .into(_database.reminderLog)
        .insert(
          ReminderLogCompanion.insert(
            id: const Uuid().v4(),
            reminderId: id,
            kind: kind.name,
            dueOn: reminder.dueOn,
            at: now.toUtc(),
          ),
        );
    await _writeState(moved);

    return _reminderById(id);
  });

  Future<Reminder> _change(String id, Reminder Function(Reminder) change) =>
      _database.transaction(() async {
        await _writeState(change(await _reminderById(id)));

        return _reminderById(id);
      });

  /// The columns the schedule moves — never the ones an edit owns.
  Future<void> _writeState(Reminder reminder) =>
      (_database.update(
        _database.reminders,
      )..where((row) => row.id.equals(reminder.id))).write(
        RemindersCompanion(
          dueOn: Value(reminder.dueOn),
          doneAt: Value(reminder.doneAt),
          pausedAt: Value(reminder.pausedAt),
        ),
      );

  Future<Reminder> _reminderById(String id) async =>
      (await _read((row) => row.id.equals(id))).single;

  Future<List<Reminder>> _read(
    Expression<bool> Function($RemindersTable row) where, {
    List<OrderingTerm Function($RemindersTable row)> orderBy = const [],
  }) async {
    final (query, lastDoneAt) = _select(where, orderBy: orderBy);
    final rows = await query.get();

    return [for (final row in rows) _fromRow(row, lastDoneAt)];
  }

  /// Reminders with [Reminder.lastDoneAt] beside them — the latest «Виконано»
  /// of each, found by `max` over the same sortable ISO text — and with
  /// [Reminder.documentTitle], by a left join: most reminders have no paper.
  ///
  /// The column is handed back with the query because a row is read by that
  /// very expression, not by an equal one built again.
  (JoinedSelectStatement<HasResultSet, dynamic>, Expression<DateTime>) _select(
    Expression<bool> Function($RemindersTable row) where, {
    List<OrderingTerm Function($RemindersTable row)> orderBy = const [],
  }) {
    final reminders = _database.reminders;
    final log = _database.reminderLog;
    final lastDoneAt = subqueryExpression<DateTime>(
      _database.selectOnly(log)
        ..addColumns([log.at.max()])
        ..where(
          log.reminderId.equalsExp(reminders.id) &
              log.kind.equals(ReminderLogKind.done.name),
        ),
    );
    final query =
        (_database.select(reminders)
              ..where(where)
              ..orderBy(orderBy))
            .addColumns([lastDoneAt])
          ..join([
            leftOuterJoin(
              _database.documents,
              _database.documents.id.equalsExp(reminders.documentId),
            ),
          ]);

    return (query, lastDoneAt);
  }

  Reminder _fromRow(TypedResult row, Expression<DateTime> lastDoneAt) =>
      _toReminder(row.readTable(_database.reminders)).copyWith(
        lastDoneAt: row.read(lastDoneAt),
        documentTitle: row.readTableOrNull(_database.documents)?.title,
      );

  Future<ReminderLogEntry?> _lastLogOf(String reminderId) async {
    final row =
        await (_database.select(_database.reminderLog)
              ..where((row) => row.reminderId.equals(reminderId))
              ..orderBy([(row) => OrderingTerm.desc(row.at)])
              ..limit(1))
            .getSingleOrNull();

    return row == null ? null : _toLogEntry(row);
  }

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
    pausedAt: row.pausedAt,
  );

  ReminderLogEntry _toLogEntry(ReminderLogRow row) => ReminderLogEntry(
    id: row.id,
    kind: ReminderLogKind.values.byName(row.kind),
    dueOn: row.dueOn,
    at: row.at,
    note: row.note,
  );
}
