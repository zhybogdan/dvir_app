import 'package:drift/native.dart';
import 'package:dvir/core/database/app_database.dart';
import 'package:dvir/features/Auth/application/auth_controller.dart';
import 'package:dvir/features/Auth/data/auth_repository_impl.dart';
import 'package:dvir/features/Auth/data/auth_repository_local.dart';
import 'package:dvir/features/Home/data/scopes_repository_impl.dart';
import 'package:dvir/features/Home/data/scopes_repository_local.dart';
import 'package:dvir/features/Reminders/application/reminders_controller.dart';
import 'package:dvir/features/Reminders/data/reminders_repository.dart';
import 'package:dvir/features/Reminders/data/reminders_repository_local.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/features/Units/application/unit_actions_controller.dart';
import 'package:dvir/features/Units/data/units_repository_impl.dart';
import 'package:dvir/features/Units/data/units_repository_local.dart';
import 'package:dvir/features/Units/domain/types/unit_type.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// «Скоро» lists every object's dates and is read once for the session, so an
// object deleted elsewhere must take its rows off it — or a row would lead to
// a hub that no longer exists.
void main() {
  late AppDatabase database;
  late ProviderContainer container;
  late LocalUnitsRepository units;
  late LocalRemindersRepository reminders;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    units = LocalUnitsRepository(database);
    reminders = LocalRemindersRepository(database);

    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWith(
          (ref) => const LocalAuthRepository(),
        ),
        unitsRepositoryProvider.overrideWith((ref) => units),
        scopesRepositoryProvider.overrideWith(
          (ref) => LocalScopesRepository(units, database),
        ),
        remindersRepositoryProvider.overrideWith((ref) => reminders),
      ],
    );
    // Delete refreshes the home list, which waits for auth: see
    // scope_list_is_current_test.dart.
    container.listen(authStateProvider, (previous, next) {});
  });
  tearDown(() async {
    container.dispose();
    await database.close();
  });

  Future<List<String>> openTitles() async => [
    for (final one in await container.read(openRemindersProvider.future))
      one.reminder.title,
  ];

  test('deleting an object takes its reminders and its rooms\' off', () async {
    await container.read(authStateProvider.future);
    final house = await units.createUnit(
      label: 'Будинок',
      type: UnitType.house,
    );
    final boilerRoom = await units.createUnit(
      label: 'Котельня',
      type: UnitType.room,
      parentId: house.id,
    );
    final garage = await units.createUnit(
      label: 'Гараж',
      type: UnitType.garage,
    );
    for (final (unit, title) in [
      (house, 'Страховка'),
      (boilerRoom, 'Котел'),
      (garage, 'Ворота'),
    ]) {
      await reminders.addReminder(
        scope: ScopeRef.unit(unit.id),
        title: title,
        dueOn: DateTime(2027, 3, 15),
      );
    }
    expect(await openTitles(), hasLength(3));

    final actions = unitActionsProvider(house.id);
    container.listen(actions, (previous, next) {});
    expect(await container.read(actions.notifier).delete(), isTrue);

    expect(await openTitles(), ['Ворота']);
  });
}
