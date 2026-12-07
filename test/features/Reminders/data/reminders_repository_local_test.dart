import 'package:drift/native.dart';
import 'package:dvir/core/database/app_database.dart';
import 'package:dvir/features/Reminders/data/reminders_repository_local.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/domain/reminder_schedule.dart';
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

    await repository.updateReminder(
      reminder.completedOn(DateTime(2027, 3, 15, 12)),
    );

    final stored = (await repository.remindersOf(scope)).single;
    expect(stored.dueOn, DateTime.utc(2028, 3, 15));
    expect(stored.doneAt, isNull);
  });

  test('«Виконано» on a one-off is kept as done', () async {
    await add('Повірка лічильника', DateTime(2027, 3, 15));
    final reminder = (await repository.remindersOf(scope)).single;

    await repository.updateReminder(
      reminder.completedOn(DateTime(2027, 3, 15, 12)),
    );

    expect((await repository.remindersOf(scope)).single.doneAt, isNotNull);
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
}
