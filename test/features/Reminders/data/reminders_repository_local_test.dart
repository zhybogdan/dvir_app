import 'package:drift/native.dart';
import 'package:dvir/core/database/app_database.dart';
import 'package:dvir/core/database/local_scope.dart';
import 'package:dvir/features/Reminders/data/reminders_repository_local.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/domain/types/reminder_log_kind.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/features/Units/data/units_repository_local.dart';
import 'package:dvir/features/Units/domain/types/unit_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late LocalRemindersRepository repository;
  late ScopeRef scope;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    repository = LocalRemindersRepository(database);

    final unit = await LocalUnitsRepository(
      database,
    ).createUnit(label: 'Будинок', type: UnitType.house);
    scope = ScopeRef.unit(unit.id);
  });
  tearDown(() => database.close());

  Future<void> add(String title, DateTime dueOn, {int? repeatMonths}) =>
      repository.addReminder(
        scope: scope,
        title: title,
        dueOn: dueOn,
        repeatMonths: repeatMonths,
      );

  Future<List<String>> titles() async =>
      (await repository.remindersOf(scope)).map((one) => one.title).toList();

  test('a reminder comes back with what it was given', () async {
    await repository.addReminder(
      scope: scope,
      title: 'Страховка',
      dueOn: DateTime(2027, 3, 15),
      leadDays: 7,
      repeatMonths: 12,
    );

    final stored = (await repository.remindersOf(scope)).single;

    expect(stored.title, 'Страховка');
    expect(stored.dueOn, DateTime.utc(2027, 3, 15));
    expect(stored.leadDays, 7);
    expect(stored.repeatMonths, 12);
    expect(stored.documentId, isNull);
    expect(stored.doneAt, isNull);
  });

  test('the lead defaults to a month', () async {
    await add('Котел', DateTime(2027, 3, 15));

    expect(
      (await repository.remindersOf(scope)).single.leadDays,
      Reminder.defaultLeadDays,
    );
  });

  // A picker hands back local midnight; kept as it is, Kyiv's midnight would
  // be stored as 22:00 the evening before and read back as the wrong day.
  test('the time of day is dropped, the day is kept', () async {
    await add('Котел', DateTime(2027, 3, 15, 23, 30));

    expect(
      (await repository.remindersOf(scope)).single.dueOn,
      DateTime.utc(2027, 3, 15),
    );
  });

  test('the nearest date comes first, whatever was added first', () async {
    await add('Котел', DateTime(2027, 9, 1));
    await add('Страховка', DateTime(2027, 3, 15));
    await add('Фільтр', DateTime(2027, 1, 10));

    expect(await titles(), ['Фільтр', 'Страховка', 'Котел']);
  });

  test('«Виконано» on a repeating one is saved as its next date', () async {
    await add('Страховка', DateTime(2027, 3, 15), repeatMonths: 12);
    final reminder = (await repository.remindersOf(scope)).single;

    final saved = await repository.completeReminder(
      reminder.id,
      DateTime(2027, 3, 15, 12),
    );

    final stored = (await repository.remindersOf(scope)).single;
    expect(stored, saved);
    expect(stored.dueOn, DateTime.utc(2028, 3, 15));
    expect(stored.doneAt, isNull);
  });

  test('«Виконано» on a one-off is kept as done', () async {
    await add('Повірка лічильника', DateTime(2027, 3, 15));
    final reminder = (await repository.remindersOf(scope)).single;

    await repository.completeReminder(reminder.id, DateTime(2027, 3, 15, 12));

    expect((await repository.remindersOf(scope)).single.doneAt, isNotNull);
  });

  test('«Виконано» leaves a line with the date it closed', () async {
    await add('Котел', DateTime(2027, 3, 15), repeatMonths: 12);
    final reminder = (await repository.remindersOf(scope)).single;

    await repository.completeReminder(reminder.id, DateTime(2027, 3, 20, 12));

    final line = (await repository.logOf(reminder.id)).single;
    expect(line.kind, ReminderLogKind.done);
    expect(line.dueOn, DateTime.utc(2027, 3, 15));
    expect(line.note, isNull);
  });

  test('a skip moves the date and is told apart in the history', () async {
    await add('Фільтр', DateTime(2027, 3, 15), repeatMonths: 6);
    final reminder = (await repository.remindersOf(scope)).single;

    final saved = await repository.skipReminder(
      reminder.id,
      DateTime(2027, 3, 15, 12),
    );

    expect(saved.dueOn, DateTime.utc(2027, 9, 15));
    expect(
      (await repository.logOf(reminder.id)).single.kind,
      ReminderLogKind.skipped,
    );
  });

  test('a skip that is refused writes no line', () async {
    await add('Повірка', DateTime(2027, 3, 15));
    final reminder = (await repository.remindersOf(scope)).single;

    await expectLater(
      repository.skipReminder(reminder.id, DateTime(2027, 3, 15, 12)),
      throwsStateError,
    );

    expect(await repository.logOf(reminder.id), isEmpty);
  });

  test('the history reads latest first', () async {
    await add('Котел', DateTime(2027, 3, 15), repeatMonths: 12);
    final id = (await repository.remindersOf(scope)).single.id;

    await repository.completeReminder(id, DateTime(2027, 3, 15, 12));
    await repository.skipReminder(id, DateTime(2028, 3, 15, 12));

    expect((await repository.logOf(id)).map((line) => line.kind).toList(), [
      ReminderLogKind.skipped,
      ReminderLogKind.done,
    ]);
  });

  test('undo puts a repeating date back and drops its line', () async {
    await add('Котел', DateTime(2027, 3, 15), repeatMonths: 12);
    final id = (await repository.remindersOf(scope)).single.id;
    await repository.completeReminder(id, DateTime(2027, 3, 15, 12));

    final restored = await repository.undoLastLog(id);

    expect(restored.dueOn, DateTime.utc(2027, 3, 15));
    expect((await repository.remindersOf(scope)).single, restored);
    expect(await repository.logOf(id), isEmpty);
  });

  test('undo reopens a closed one-off', () async {
    await add('Повірка', DateTime(2027, 3, 15));
    final id = (await repository.remindersOf(scope)).single.id;
    await repository.completeReminder(id, DateTime(2027, 3, 20, 12));

    final restored = await repository.undoLastLog(id);

    expect(restored.doneAt, isNull);
    expect(restored.dueOn, DateTime.utc(2027, 3, 15));
    expect(await repository.logOf(id), isEmpty);
  });

  test('undo takes back only the latest line', () async {
    await add('Котел', DateTime(2027, 3, 15), repeatMonths: 12);
    final id = (await repository.remindersOf(scope)).single.id;
    await repository.completeReminder(id, DateTime(2027, 3, 15, 12));
    await repository.completeReminder(id, DateTime(2028, 3, 15, 12));

    final restored = await repository.undoLastLog(id);

    expect(restored.dueOn, DateTime.utc(2028, 3, 15));
    expect(
      (await repository.logOf(id)).single.dueOn,
      DateTime.utc(2027, 3, 15),
    );
  });

  test('undo with no history is refused', () async {
    await add('Котел', DateTime(2027, 3, 15));
    final id = (await repository.remindersOf(scope)).single.id;

    await expectLater(repository.undoLastLog(id), throwsStateError);
  });

  test('a pause is kept and a resume clears it', () async {
    await add('Котел', DateTime(2027, 3, 15), repeatMonths: 12);
    final id = (await repository.remindersOf(scope)).single.id;

    await repository.pauseReminder(id, DateTime(2027, 1, 10, 12));
    expect((await repository.remindersOf(scope)).single.pausedAt, isNotNull);

    final resumed = await repository.resumeReminder(
      id,
      DateTime(2028, 6, 1, 12),
    );
    final stored = (await repository.remindersOf(scope)).single;
    expect(stored, resumed);
    expect(stored.pausedAt, isNull);
    expect(stored.dueOn, DateTime.utc(2029, 3, 15));
  });

  test('an edit does not reopen, close or resume a reminder', () async {
    await add('Повірка', DateTime(2027, 3, 15));
    final id = (await repository.remindersOf(scope)).single.id;
    await repository.pauseReminder(id, DateTime(2027, 1, 10, 12));
    final paused = (await repository.remindersOf(scope)).single;

    await repository.updateReminder(
      paused.copyWith(title: 'Повірка лічильника', pausedAt: null),
    );

    final stored = (await repository.remindersOf(scope)).single;
    expect(stored.title, 'Повірка лічильника');
    expect(stored.pausedAt, isNotNull);
  });

  test('a note is trimmed, and a blank one clears it', () async {
    await add('Котел', DateTime(2027, 3, 15), repeatMonths: 12);
    final id = (await repository.remindersOf(scope)).single.id;
    await repository.completeReminder(id, DateTime(2027, 3, 15, 12));
    final lineId = (await repository.logOf(id)).single.id;

    await repository.setLogNote(lineId, '  Замінили анод  ');
    expect((await repository.logOf(id)).single.note, 'Замінили анод');

    await repository.setLogNote(lineId, '   ');
    expect((await repository.logOf(id)).single.note, isNull);
  });

  test('a deleted reminder takes its history with it', () async {
    await add('Котел', DateTime(2027, 3, 15), repeatMonths: 12);
    final id = (await repository.remindersOf(scope)).single.id;
    await repository.completeReminder(id, DateTime(2027, 3, 15, 12));

    await repository.deleteReminder(id);

    expect(await database.select(database.reminderLog).get(), isEmpty);
  });

  test('the list carries the latest «Виконано», not a skip', () async {
    await add('Котел', DateTime(2027, 3, 15), repeatMonths: 12);
    final id = (await repository.remindersOf(scope)).single.id;
    expect((await repository.remindersOf(scope)).single.lastDoneAt, isNull);

    await repository.completeReminder(id, DateTime(2027, 3, 20, 12));
    await repository.completeReminder(id, DateTime(2028, 3, 18, 12));
    await repository.skipReminder(id, DateTime(2029, 3, 15, 12));

    expect(
      (await repository.remindersOf(scope)).single.lastDoneAt,
      DateTime(2028, 3, 18, 12).toUtc(),
    );
  });

  test('an undone «Виконано» is no longer the latest', () async {
    await add('Котел', DateTime(2027, 3, 15), repeatMonths: 12);
    final id = (await repository.remindersOf(scope)).single.id;
    await repository.completeReminder(id, DateTime(2027, 3, 20, 12));

    await repository.undoLastLog(id);

    expect((await repository.remindersOf(scope)).single.lastDoneAt, isNull);
  });

  test("one reminder's history is not read into another", () async {
    await add('Котел', DateTime(2027, 3, 15), repeatMonths: 12);
    await add('Фільтр', DateTime(2027, 4, 15), repeatMonths: 6);
    final boiler = (await repository.remindersOf(scope)).first.id;
    await repository.completeReminder(boiler, DateTime(2027, 3, 20, 12));

    final list = await repository.remindersOf(scope);
    expect(list.firstWhere((one) => one.title == 'Фільтр').lastDoneAt, isNull);
  });

  test('an edit changes the fields and leaves the row where it is', () async {
    await add('Страховка', DateTime(2027, 3, 15));
    final reminder = (await repository.remindersOf(scope)).single;

    await repository.updateReminder(
      reminder.copyWith(title: 'Страховка КАСКО', leadDays: 90),
    );

    final stored = (await repository.remindersOf(scope)).single;
    expect(stored.id, reminder.id);
    expect(stored.title, 'Страховка КАСКО');
    expect(stored.leadDays, 90);
  });

  test('a deleted reminder is gone', () async {
    await add('Котел', DateTime(2027, 3, 15));
    final reminder = (await repository.remindersOf(scope)).single;

    await repository.deleteReminder(reminder.id);

    expect(await repository.remindersOf(scope), isEmpty);
  });

  test("another object's reminders are not listed", () async {
    final garage = await LocalUnitsRepository(
      database,
    ).createUnit(label: 'Гараж', type: UnitType.garage);
    await repository.addReminder(
      scope: ScopeRef.unit(garage.id),
      title: 'Ворота',
      dueOn: DateTime(2027, 3, 15),
    );

    expect(await repository.remindersOf(scope), isEmpty);
  });

  group('the paper a reminder was set from', () {
    Future<void> addPaper(String id, String title) => database
        .into(database.documents)
        .insert(
          DocumentsCompanion.insert(
            id: id,
            unitId: scope.unitId,
            title: title,
            storagePath: '${scope.unitId}/$id.pdf',
            createdAt: DateTime.utc(2026, 11, 2),
          ),
        );

    test('is named with the reminder', () async {
      await addPaper('d1', 'Поліс КАСКО');
      await repository.addReminder(
        scope: scope,
        title: 'Страховка',
        dueOn: DateTime(2027, 3, 15),
        documentId: 'd1',
      );
      await add('Котел', DateTime(2027, 5, 1));

      final [insurance, boiler] = await repository.remindersOf(scope);

      expect(insurance.documentTitle, 'Поліс КАСКО');
      expect(boiler.documentTitle, isNull);
      expect(
        (await repository.openReminders()).first.reminder.documentTitle,
        'Поліс КАСКО',
      );
    });

    test('goes from the reminder when the paper is deleted', () async {
      await addPaper('d1', 'Поліс КАСКО');
      await repository.addReminder(
        scope: scope,
        title: 'Страховка',
        dueOn: DateTime(2027, 3, 15),
        documentId: 'd1',
      );

      await (database.delete(
        database.documents,
      )..where((row) => row.id.equals('d1'))).go();

      final insurance = (await repository.remindersOf(scope)).single;
      expect(insurance.documentId, isNull);
      expect(insurance.documentTitle, isNull);
    });
  });

  group('openReminders', () {
    late ScopeRef garage;
    late ScopeRef boilerRoom;

    setUp(() async {
      final units = LocalUnitsRepository(database);
      garage = ScopeRef.unit(
        (await units.createUnit(label: 'Гараж', type: UnitType.garage)).id,
      );
      boilerRoom = ScopeRef.unit(
        (await units.createUnit(
          label: 'Котельня',
          type: UnitType.room,
          parentId: scope.unitId,
        )).id,
      );
    });

    Future<void> addTo(ScopeRef where, String title, DateTime dueOn) =>
        repository.addReminder(scope: where, title: title, dueOn: dueOn);

    test('reads every object, nested ones included, nearest first', () async {
      await addTo(scope, 'Страховка', DateTime(2027, 9, 1));
      await addTo(garage, 'Ворота', DateTime(2027, 3, 15));
      await addTo(boilerRoom, 'Котел', DateTime(2027, 1, 10));

      final open = await repository.openReminders();

      expect(
        [for (final one in open) (one.objectLabel, one.reminder.title)],
        [('Котельня', 'Котел'), ('Гараж', 'Ворота'), ('Будинок', 'Страховка')],
      );
      expect(open.first.scope, boilerRoom);
      expect(
        [for (final one in open) one.parentLabel],
        ['Будинок', null, null],
      );
    });

    test('leaves out a closed one-off and a paused one', () async {
      await addTo(scope, 'Гарантія', DateTime(2027, 1, 10));
      await addTo(garage, 'Ворота', DateTime(2027, 3, 15));
      await addTo(boilerRoom, 'Котел', DateTime(2027, 5, 1));
      final warranty = (await repository.remindersOf(scope)).single;
      final gate = (await repository.remindersOf(garage)).single;

      await repository.completeReminder(warranty.id, DateTime(2027, 1, 10));
      await repository.pauseReminder(gate.id, DateTime(2027, 1, 10));

      expect(
        (await repository.openReminders()).map((one) => one.reminder.title),
        ['Котел'],
      );
    });

    test('a repeating one stays open after «Виконано»', () async {
      await repository.addReminder(
        scope: garage,
        title: 'Ворота',
        dueOn: DateTime(2027, 3, 15),
        repeatMonths: 12,
      );
      final gate = (await repository.remindersOf(garage)).single;

      await repository.completeReminder(gate.id, DateTime(2027, 3, 15, 12));

      final open = (await repository.openReminders()).single;
      expect(open.reminder.dueOn, DateTime.utc(2028, 3, 15));
      expect(open.reminder.lastDoneAt, isNotNull);
    });

    test('an object deleted takes its reminders with it', () async {
      await addTo(boilerRoom, 'Котел', DateTime(2027, 1, 10));

      await LocalUnitsRepository(database).deleteUnit(scope.unitId);

      expect(await repository.openReminders(), isEmpty);
    });
  });
}
