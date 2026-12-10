import 'package:drift/native.dart';
import 'package:dvir/core/config/app_locales.dart';
import 'package:dvir/core/database/app_database.dart';
import 'package:dvir/features/Reminders/application/reminder_alerts_sync.dart';
import 'package:dvir/features/Reminders/application/reminders_controller.dart';
import 'package:dvir/features/Reminders/data/reminder_notifications.dart';
import 'package:dvir/features/Reminders/data/reminders_repository.dart';
import 'package:dvir/features/Reminders/data/reminders_repository_local.dart';
import 'package:dvir/features/Reminders/domain/reminder_schedule.dart';
import 'package:dvir/features/Settings/application/locale_controller.dart';
import 'package:dvir/features/Settings/data/settings_repository.dart';
import 'package:dvir/features/Settings/data/settings_repository_impl.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/features/Units/data/units_repository_local.dart';
import 'package:dvir/features/Units/domain/types/unit_type.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Remembers the last list it was given, as the phone's clock would.
class _Clock implements ReminderNotifications {
  List<ReminderNotice> notices = const [];
  String? channelName;
  int calls = 0;
  int asked = 0;

  @override
  Future<void> replaceAll(
    List<ReminderNotice> notices, {
    required String channelName,
  }) async {
    calls++;
    this.notices = notices;
    this.channelName = channelName;
  }

  @override
  Future<bool> requestPermission() async {
    asked++;

    return true;
  }

  @override
  Future<bool> launchedFromNotice() async => false;

  @override
  Stream<void> get taps => const Stream.empty();
}

class _Settings implements SettingsRepository {
  @override
  ThemeMode themeMode = ThemeMode.system;

  @override
  Locale? locale = AppLocales.uk;

  @override
  Future<void> setThemeMode(ThemeMode mode) async => themeMode = mode;

  @override
  Future<void> setLocale(Locale value) async => locale = value;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;
  late ProviderContainer container;
  late _Clock clock;
  late ScopeRef scope;

  // Far enough that both of its notifications are still ahead.
  final dueOn = ReminderSchedule.dayOf(
    DateTime.now().add(const Duration(days: 60)),
  );

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    clock = _Clock();
    container = ProviderContainer(
      overrides: [
        remindersRepositoryProvider.overrideWith(
          (ref) => LocalRemindersRepository(database),
        ),
        reminderNotificationsProvider.overrideWithValue(clock),
        settingsRepositoryProvider.overrideWithValue(_Settings()),
      ],
    );

    final unit = await LocalUnitsRepository(
      database,
    ).createUnit(label: 'Будинок', type: UnitType.house);
    scope = ScopeRef.unit(unit.id);

    // What the app does: it listens for the whole session.
    container
      ..listen(reminderAlertsSyncProvider, (_, _) {})
      ..listen(reminderActionsProvider(scope), (_, _) {});
  });
  tearDown(() async {
    container.dispose();
    await database.close();
  });

  Future<void> settled() => container.read(reminderAlertsSyncProvider.future);

  test('starts by setting what is open, even when nothing is', () async {
    await settled();

    expect(clock.calls, 1);
    expect(clock.notices, isEmpty);
    expect(clock.channelName, 'Нагадування');
  });

  test('a reminder added is set at once, worded for the phone', () async {
    await settled();

    await container
        .read(reminderActionsProvider(scope).notifier)
        .add(title: 'Страховка', dueOn: dueOn);
    await settled();

    expect(
      [for (final notice in clock.notices) notice.title],
      ['Страховка', 'Страховка'],
    );
    expect(
      [for (final notice in clock.notices) notice.body],
      ['Через 30 днів · Будинок', 'Сьогодні · Будинок'],
    );
  });

  test('adding a reminder asks whether notifications may be shown', () async {
    expect(clock.asked, 0);

    await container
        .read(reminderActionsProvider(scope).notifier)
        .add(title: 'Страховка', dueOn: dueOn);
    await pumpEventQueue();

    expect(clock.asked, 1);
  });

  test('«Виконано» on a one-off takes its notifications away', () async {
    final actions = container.read(reminderActionsProvider(scope).notifier);
    await actions.add(title: 'Повірка', dueOn: dueOn);
    await settled();
    expect(clock.notices, hasLength(2));

    final reminder = (await container.read(
      remindersProvider(scope).future,
    )).single;
    await actions.complete(reminder);
    await settled();

    expect(clock.notices, isEmpty);
  });

  test('another language rewords what is already set', () async {
    await container
        .read(reminderActionsProvider(scope).notifier)
        .add(title: 'Котел', dueOn: dueOn);
    await settled();

    await container
        .read(localeControllerProvider.notifier)
        .select(AppLocales.en);
    await settled();

    expect(clock.channelName, 'Reminders');
    expect(clock.notices.last.body, 'Today · Будинок');
  });
}
