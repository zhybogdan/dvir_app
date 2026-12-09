import 'package:drift/native.dart';
import 'package:dvir/core/database/app_database.dart';
import 'package:dvir/features/Reminders/application/reminders_controller.dart';
import 'package:dvir/features/Reminders/data/reminders_repository.dart';
import 'package:dvir/features/Reminders/data/reminders_repository_local.dart';
import 'package:dvir/features/Reminders/domain/reminder_schedule.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/features/Units/data/units_repository_local.dart';
import 'package:dvir/features/Units/domain/types/unit_type.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late ProviderContainer container;
  late ScopeRef scope;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        remindersRepositoryProvider.overrideWith(
          (ref) => LocalRemindersRepository(database),
        ),
      ],
    );

    final unit = await LocalUnitsRepository(
      database,
    ).createUnit(label: 'Будинок', type: UnitType.house);
    scope = ScopeRef.unit(unit.id);

    // What the section does: without a listener the actions are disposed
    // before they answer.
    container.listen(reminderActionsProvider(scope), (_, _) {});
  });
  tearDown(() async {
    container.dispose();
    await database.close();
  });

  ReminderActions actions() =>
      container.read(reminderActionsProvider(scope).notifier);

  test('an added reminder shows up in the list already read', () async {
    expect(await container.read(remindersProvider(scope).future), isEmpty);

    final added = await actions().add(
      title: 'Страховка',
      dueOn: DateTime(2027, 3, 15),
    );

    expect(added, isTrue);
    final list = await container.read(remindersProvider(scope).future);
    expect(list.single.title, 'Страховка');
  });

  test('«Виконано» on a repeating one moves it past today', () async {
    await actions().add(
      title: 'Котел',
      dueOn: DateTime(2024, 3, 15),
      repeatMonths: 12,
    );
    final reminder = (await container.read(
      remindersProvider(scope).future,
    )).single;

    await actions().complete(reminder);

    final stored = (await container.read(
      remindersProvider(scope).future,
    )).single;
    expect(stored.daysLeftOn(DateTime.now()), greaterThan(0));
    expect(stored.doneAt, isNull);
  });

  test('«Виконано» on a one-off closes it', () async {
    await actions().add(title: 'Повірка', dueOn: DateTime(2024, 3, 15));
    final reminder = (await container.read(
      remindersProvider(scope).future,
    )).single;

    await actions().complete(reminder);

    final stored = (await container.read(
      remindersProvider(scope).future,
    )).single;
    expect(stored.doneAt, isNotNull);
  });

  test('«Скасувати» after «Виконано» puts the date back', () async {
    await actions().add(
      title: 'Котел',
      dueOn: DateTime(2024, 3, 15),
      repeatMonths: 12,
    );
    final reminder = (await container.read(
      remindersProvider(scope).future,
    )).single;
    await actions().complete(reminder);

    final restored = await actions().undo(reminder.id);

    expect(restored?.dueOn, reminder.dueOn);
    final stored = (await container.read(
      remindersProvider(scope).future,
    )).single;
    expect(stored.dueOn, reminder.dueOn);
  });

  test('«Пропустити раз» moves a repeating one past today', () async {
    await actions().add(
      title: 'Фільтр',
      dueOn: DateTime(2024, 3, 15),
      repeatMonths: 6,
    );
    final reminder = (await container.read(
      remindersProvider(scope).future,
    )).single;

    final saved = await actions().skip(reminder);

    expect(saved?.daysLeftOn(DateTime.now()), greaterThan(0));
  });

  test('«Пропустити раз» on a one-off is a failure, not a throw', () async {
    await actions().add(title: 'Повірка', dueOn: DateTime(2024, 3, 15));
    final reminder = (await container.read(
      remindersProvider(scope).future,
    )).single;

    expect(await actions().skip(reminder), isNull);
    expect(container.read(reminderActionsProvider(scope)).hasError, isTrue);
  });

  test('«Відкласти» on an overdue one counts from today', () async {
    await actions().add(title: 'Котел', dueOn: DateTime(2024, 3, 15));
    final reminder = (await container.read(
      remindersProvider(scope).future,
    )).single;

    await actions().postpone(reminder, days: 7);

    final stored = (await container.read(
      remindersProvider(scope).future,
    )).single;
    expect(stored.daysLeftOn(DateTime.now()), 7);
  });

  test('a picked day is stored as that calendar day', () async {
    await actions().add(title: 'Котел', dueOn: DateTime(2027, 3, 15));
    final reminder = (await container.read(
      remindersProvider(scope).future,
    )).single;

    await actions().moveTo(reminder, DateTime(2027, 4, 2));

    final stored = (await container.read(
      remindersProvider(scope).future,
    )).single;
    expect(stored.dueOn, DateTime.utc(2027, 4, 2));
  });

  test('«Скасувати» after the screen is gone does nothing', () async {
    const elsewhere = ScopeRef.unit('elsewhere');
    final subscription = container.listen(
      reminderActionsProvider(elsewhere),
      (_, _) {},
    );
    final notifier = container.read(
      reminderActionsProvider(elsewhere).notifier,
    );
    subscription.close();
    await container.pump();

    expect(await notifier.undo('any'), isNull);
  });

  test('a note set on a line is read back with the history', () async {
    await actions().add(
      title: 'Котел',
      dueOn: DateTime(2024, 3, 15),
      repeatMonths: 12,
    );
    final reminder = (await container.read(
      remindersProvider(scope).future,
    )).single;
    await actions().complete(reminder);
    final line = (await container.read(
      reminderLogProvider(reminder.id).future,
    )).single;
    final subscription = container.listen(
      reminderLogProvider(reminder.id),
      (_, _) {},
    );

    await actions().setNote(line, reminder.id, 'Замінили анод');

    final lines = await container.read(reminderLogProvider(reminder.id).future);
    expect(lines.single.note, 'Замінили анод');
    subscription.close();
  });

  test('a removed reminder leaves the list', () async {
    await actions().add(title: 'Фільтр', dueOn: DateTime(2027, 1, 10));
    final reminder = (await container.read(
      remindersProvider(scope).future,
    )).single;

    await actions().remove(reminder.id);

    expect(await container.read(remindersProvider(scope).future), isEmpty);
  });

  group('the list across objects', () {
    Future<List<String>> openTitles() async => [
      for (final one in await container.read(openRemindersProvider.future))
        one.reminder.title,
    ];

    // Read first, as «Скоро» will: a list that was never read would be
    // fresh anyway and prove nothing.
    test('an added reminder shows up in it', () async {
      expect(await openTitles(), isEmpty);

      await actions().add(title: 'Страховка', dueOn: DateTime(2027, 3, 15));

      expect(await openTitles(), ['Страховка']);
    });

    test('a closed one-off and a paused one leave it', () async {
      await actions().add(title: 'Повірка', dueOn: DateTime(2027, 1, 10));
      await actions().add(title: 'Котел', dueOn: DateTime(2027, 3, 15));
      final [check, boiler] = await container.read(
        remindersProvider(scope).future,
      );
      expect(await openTitles(), ['Повірка', 'Котел']);

      await actions().complete(check);
      expect(await openTitles(), ['Котел']);

      await actions().pause(boiler);
      expect(await openTitles(), isEmpty);
    });

    test('a moved date is seen in it', () async {
      await actions().add(title: 'Котел', dueOn: DateTime(2027, 3, 15));
      final reminder = (await container.read(
        remindersProvider(scope).future,
      )).single;
      await openTitles();

      await actions().moveTo(reminder, DateTime(2027, 4, 2));

      final open = await container.read(openRemindersProvider.future);
      expect(open.single.reminder.dueOn, DateTime.utc(2027, 4, 2));
    });
  });

  test('a refusal is carried by the actions, not thrown', () async {
    // An object that does not exist: the foreign key refuses the row.
    const nowhere = ScopeRef.unit('no-such-object');
    container.listen(reminderActionsProvider(nowhere), (_, _) {});

    final added = await container
        .read(reminderActionsProvider(nowhere).notifier)
        .add(title: 'Ворота', dueOn: DateTime(2027, 1, 10));

    expect(added, isFalse);
    expect(container.read(reminderActionsProvider(nowhere)).hasError, isTrue);
  });
}
