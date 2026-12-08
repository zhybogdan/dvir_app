import 'package:dvir/core/config/app_locales.dart';
import 'package:dvir/core/extensions/date_time_x.dart';
import 'package:dvir/features/Members/application/unit_members_controller.dart';
import 'package:dvir/features/Reminders/application/reminders_controller.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/presentation/screens/reminders_screen.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/features/Units/application/unit_controller.dart';
import 'package:dvir/features/Units/domain/models/unit.dart';
import 'package:dvir/features/Units/domain/types/unit_type.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:dvir/l10n/app_localizations_uk.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// The object's own list is where a closed one-off is still seen — the hub
// keeps to what is ahead — and where it can be dropped.

const _scope = ScopeRef.unit('u1');

Future<void> _pump(WidgetTester tester, List<Reminder> reminders) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        isUnitKeeperProvider('u1').overrideWithValue(true),
        unitProvider('u1').overrideWith(
          (ref) async =>
              const Unit(id: 'u1', label: 'Дім', type: UnitType.house),
        ),
        remindersProvider(_scope).overrideWith((ref) async => reminders),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocales.delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const UnitRemindersScreen(unitId: 'u1'),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  final l10n = AppLocalizationsUk();
  final later = DateTime.utc(DateTime.now().year + 1, 3, 15);

  testWidgets('what is ahead comes first, the closed ones under a heading', (
    tester,
  ) async {
    final doneAt = DateTime(2026, 11, 2, 12);
    await _pump(tester, [
      Reminder(id: 'r1', title: 'Страховка', dueOn: later),
      Reminder(
        id: 'r2',
        title: 'Повірка',
        dueOn: DateTime.utc(2026, 11, 1),
        doneAt: doneAt,
      ),
    ]);

    expect(find.text('Страховка'), findsOneWidget);
    expect(find.text(l10n.remindersDone), findsOneWidget);
    expect(find.text(l10n.reminderDoneOn(doneAt.asShortDate)), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Страховка')).dy,
      lessThan(tester.getTopLeft(find.text('Повірка')).dy),
    );
  });

  testWidgets('a closed one can be reopened or dropped, not done again', (
    tester,
  ) async {
    await _pump(tester, [
      Reminder(
        id: 'r2',
        title: 'Повірка',
        dueOn: DateTime.utc(2026, 11, 1),
        doneAt: DateTime(2026, 11, 2),
      ),
    ]);

    await tester.tap(find.text('Повірка'));
    await tester.pumpAndSettle();

    expect(find.text(l10n.reminderReopen), findsOneWidget);
    expect(find.text(l10n.reminderHistory), findsOneWidget);
    expect(find.text(l10n.deleteReminder), findsOneWidget);
    expect(find.text(l10n.reminderComplete), findsNothing);
    expect(find.text(l10n.editReminder), findsNothing);
  });

  testWidgets('a paused one waits under its own heading', (tester) async {
    await _pump(tester, [
      Reminder(id: 'r1', title: 'Страховка', dueOn: later),
      Reminder(
        id: 'r2',
        title: 'Котел',
        dueOn: DateTime.utc(2026, 1, 10),
        repeatMonths: 12,
        pausedAt: DateTime.utc(2026, 1, 1),
      ),
    ]);

    // The heading and the row's own word for it.
    expect(find.text(l10n.reminderPaused), findsNWidgets(2));
    expect(
      tester.getTopLeft(find.text('Страховка')).dy,
      lessThan(tester.getTopLeft(find.text('Котел')).dy),
    );

    await tester.tap(find.text('Котел'));
    await tester.pumpAndSettle();

    expect(find.text(l10n.reminderResume), findsOneWidget);
    expect(find.text(l10n.editReminder), findsOneWidget);
    expect(find.text(l10n.reminderComplete), findsNothing);
    expect(find.text(l10n.reminderPostpone), findsNothing);
  });

  testWidgets('a row says when it was last done', (tester) async {
    final lastDoneAt = DateTime(2026, 3, 20, 12);
    await _pump(tester, [
      Reminder(
        id: 'r1',
        title: 'Котел',
        dueOn: later,
        repeatMonths: 12,
        lastDoneAt: lastDoneAt,
      ),
    ]);

    expect(
      find.text(l10n.reminderLastDone(lastDoneAt.asShortDate)),
      findsOneWidget,
    );
  });

  testWidgets('an object with no dates says what belongs here', (tester) async {
    await _pump(tester, const []);

    expect(find.text(l10n.remindersEmpty), findsOneWidget);
  });
}
