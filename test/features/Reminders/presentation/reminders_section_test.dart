import 'package:dvir/app/icons.dart';
import 'package:dvir/core/config/app_locales.dart';
import 'package:dvir/core/notifications/toast_controller.dart';
import 'package:dvir/features/Members/application/unit_members_controller.dart';
import 'package:dvir/features/Reminders/data/reminders_repository.dart';
import 'package:dvir/features/Reminders/domain/models/object_reminder.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/domain/models/reminder_log_entry.dart';
import 'package:dvir/features/Reminders/domain/reminder_schedule.dart';
import 'package:dvir/features/Reminders/presentation/components/reminders_section.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/features/Shared/presentation/dv_card_list.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:dvir/l10n/app_localizations_uk.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Holds a list and keeps what was written back to it, so a test can see what
/// a tap saved without a database.
class _FakeRepository implements RemindersRepository {
  _FakeRepository(this.reminders);

  final List<Reminder> reminders;
  final List<Reminder> completed = [];

  @override
  Future<List<Reminder>> remindersOf(ScopeRef scope) async => reminders;

  @override
  Future<void> updateReminder(Reminder reminder) async {}

  @override
  Future<Reminder> completeReminder(String id, DateTime now) async {
    final saved = reminders.singleWhere((one) => one.id == id).completedOn(now);
    completed.add(saved);

    return saved;
  }

  @override
  Future<void> addReminder({
    required ScopeRef scope,
    required String title,
    required DateTime dueOn,
    int leadDays = Reminder.defaultLeadDays,
    int? repeatMonths,
    String? documentId,
  }) async {}

  @override
  Future<void> deleteReminder(String id) async {}

  // Nothing on the hub reaches these yet.
  @override
  Future<List<ObjectReminder>> openReminders() => throw UnimplementedError();

  @override
  Future<Reminder> skipReminder(String id, DateTime now) =>
      throw UnimplementedError();

  @override
  Future<Reminder> undoLastLog(String reminderId) => throw UnimplementedError();

  @override
  Future<Reminder> pauseReminder(String id, DateTime now) =>
      throw UnimplementedError();

  @override
  Future<Reminder> resumeReminder(String id, DateTime now) =>
      throw UnimplementedError();

  @override
  Future<List<ReminderLogEntry>> logOf(String reminderId) =>
      throw UnimplementedError();

  @override
  Future<void> setLogNote(String logId, String? note) =>
      throw UnimplementedError();
}

/// A reminder [days] from today — negative for one already past.
Reminder _in(int days, String title, {int? repeatMonths, DateTime? doneAt}) =>
    Reminder(
      id: title,
      title: title,
      dueOn: ReminderSchedule.dayOf(DateTime.now().add(Duration(days: days))),
      repeatMonths: repeatMonths,
      doneAt: doneAt,
    );

Future<_FakeRepository> _pump(
  WidgetTester tester, {
  required List<Reminder> reminders,
  bool canEdit = true,
}) async {
  final repository = _FakeRepository(reminders);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        isUnitKeeperProvider('u1').overrideWithValue(canEdit),
        remindersRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocales.delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: SingleChildScrollView(child: RemindersSection(unitId: 'u1')),
        ),
      ),
    ),
  );
  await tester.pump();

  return repository;
}

void main() {
  final l10n = AppLocalizationsUk();

  testWidgets('what is ahead is listed, a closed one-off is not', (
    tester,
  ) async {
    await _pump(
      tester,
      reminders: [
        _in(-3, 'Фільтр'),
        _in(0, 'Лічильник'),
        _in(10, 'Страховка'),
        _in(200, 'Котел'),
        _in(-30, 'Повірка', doneAt: DateTime.now()),
      ],
    );

    expect(find.text('Повірка'), findsNothing);
    expect(find.text(l10n.reminderOverdueDays(3)), findsOneWidget);
    expect(find.text(l10n.reminderToday), findsOneWidget);
    expect(find.text(l10n.reminderInDays(10)), findsOneWidget);
    // Further than the lead: the date says it, and no distance is shown.
    expect(find.text('Котел'), findsOneWidget);
    expect(find.text(l10n.reminderInDays(200)), findsNothing);
  });

  // The way to the rest is the card's last line, not a link under it.
  testWidgets('what is ahead lies in one card, the way on inside it', (
    tester,
  ) async {
    await _pump(
      tester,
      reminders: [
        _in(5, 'Страховка'),
        _in(-1, 'Повірка', doneAt: DateTime.now()),
      ],
    );

    Finder inCard(String text) =>
        find.descendant(of: find.byType(DvCardList), matching: find.text(text));

    expect(inCard('Страховка'), findsOneWidget);
    expect(inCard(l10n.remindersAllLink(2)), findsOneWidget);
  });

  testWidgets('with nothing ahead, no card holds the way to closed ones', (
    tester,
  ) async {
    await _pump(
      tester,
      reminders: [_in(-1, 'Повірка', doneAt: DateTime.now())],
    );

    expect(find.byType(DvCardList), findsNothing);
    expect(find.text(l10n.remindersAllLink(1)), findsOneWidget);
  });

  testWidgets('a repeat is named under the date', (tester) async {
    await _pump(tester, reminders: [_in(10, 'Страховка', repeatMonths: 12)]);

    expect(find.textContaining(l10n.reminderRepeatYearly), findsOneWidget);
  });

  testWidgets('an object with only closed ones says what belongs here', (
    tester,
  ) async {
    await _pump(
      tester,
      reminders: [_in(-1, 'Повірка', doneAt: DateTime.now())],
    );

    expect(find.text(l10n.remindersEmpty), findsOneWidget);
  });

  testWidgets('«Виконано» moves a repeating one a period on', (tester) async {
    final reminder = _in(-3, 'Фільтр', repeatMonths: 1);
    final repository = await _pump(tester, reminders: [reminder]);

    await tester.tap(find.text('Фільтр'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.reminderComplete));
    await tester.pumpAndSettle();

    final saved = repository.completed.single;
    expect(saved.doneAt, isNull);
    expect(saved.dueOn.isAfter(reminder.dueOn), isTrue);
  });

  testWidgets('past five, the rest is one tap away', (tester) async {
    await _pump(
      tester,
      reminders: [for (var day = 1; day <= 7; day++) _in(day, 'Дата $day')],
    );

    expect(find.text('Дата 5'), findsOneWidget);
    expect(find.text('Дата 6'), findsNothing);
    expect(find.text(l10n.remindersShowAll(7)), findsOneWidget);
  });

  // The hub keeps closed ones out of sight, so it must still lead to them.
  testWidgets('closed ones are reached through the link to all', (
    tester,
  ) async {
    await _pump(
      tester,
      reminders: [
        _in(10, 'Страховка'),
        _in(-5, 'Повірка', doneAt: DateTime.now()),
      ],
    );

    expect(find.text(l10n.remindersAllLink(2)), findsOneWidget);
  });

  testWidgets('a short list with nothing closed has no way out', (
    tester,
  ) async {
    await _pump(tester, reminders: [_in(10, 'Страховка')]);

    expect(find.byIcon(AppIcons.expand), findsNothing);
  });

  testWidgets('a tenant reads the dates and is offered nothing to change', (
    tester,
  ) async {
    await _pump(tester, reminders: [_in(10, 'Страховка')], canEdit: false);

    expect(find.text('Страховка'), findsOneWidget);
    expect(find.text(l10n.unitAddCta), findsNothing);

    await tester.tap(find.text('Страховка'));
    await tester.pumpAndSettle();

    expect(find.text(l10n.reminderComplete), findsNothing);
  });

  testWidgets('«Виконано» can be taken back from its toast', (tester) async {
    await _pump(tester, reminders: [_in(-3, 'Фільтр', repeatMonths: 1)]);

    await tester.tap(find.text('Фільтр'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.reminderComplete));
    await tester.pumpAndSettle();

    final toast = ProviderScope.containerOf(
      tester.element(find.byType(RemindersSection)),
    ).read(toastControllerProvider).single;
    expect(toast.actionLabel, l10n.reminderUndo);
    expect(toast.onAction, isNotNull);
  });

  testWidgets('only a repeating one can be skipped', (tester) async {
    await _pump(
      tester,
      reminders: [_in(3, 'Повірка'), _in(5, 'Фільтр', repeatMonths: 1)],
    );

    await tester.tap(find.text('Повірка'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.reminderPostpone), findsOneWidget);
    expect(find.text(l10n.reminderSkip), findsNothing);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Фільтр'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.reminderSkip), findsOneWidget);
  });

  testWidgets('a paused one stays off the hub, behind the link to all', (
    tester,
  ) async {
    await _pump(
      tester,
      reminders: [
        _in(10, 'Страховка'),
        _in(-5, 'Котел', repeatMonths: 12).copyWith(pausedAt: DateTime.now()),
      ],
    );

    expect(find.text('Котел'), findsNothing);
    expect(find.text(l10n.remindersAllLink(2)), findsOneWidget);
  });
}
