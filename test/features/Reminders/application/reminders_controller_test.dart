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

  test('a removed reminder leaves the list', () async {
    await actions().add(title: 'Фільтр', dueOn: DateTime(2027, 1, 10));
    final reminder = (await container.read(
      remindersProvider(scope).future,
    )).single;

    await actions().remove(reminder.id);

    expect(await container.read(remindersProvider(scope).future), isEmpty);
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
