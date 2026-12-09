import 'package:dvir/core/config/app_locales.dart';
import 'package:dvir/core/extensions/date_time_x.dart';
import 'package:dvir/features/Members/application/unit_members_controller.dart';
import 'package:dvir/features/Reminders/application/reminders_controller.dart';
import 'package:dvir/features/Reminders/domain/models/object_reminder.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/presentation/screens/soon_screen.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:dvir/l10n/app_localizations_uk.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

// «Скоро» is every object's dates in one list, by how near they are, each
// row saying whose date it is.

/// A calendar day [offset] days from today, kept as reminders keep it.
DateTime _day(int offset) {
  final today = DateTime.now();

  return DateTime.utc(today.year, today.month, today.day + offset);
}

ObjectReminder _row(String id, String title, String object, DateTime dueOn) =>
    ObjectReminder(
      scope: ScopeRef.unit(object),
      objectLabel: object,
      reminder: Reminder(id: id, title: title, dueOn: dueOn),
    );

Future<void> _pump(WidgetTester tester, List<ObjectReminder> rows) async {
  final router = GoRouter(
    initialLocation: '/soon',
    routes: [
      GoRoute(path: '/soon', builder: (context, state) => const SoonScreen()),
      GoRoute(
        path: '/unit/:unitId',
        builder: (context, state) =>
            Text('hub ${state.pathParameters['unitId']}'),
      ),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        isUnitKeeperProvider.overrideWith((ref, unitId) => true),
        openRemindersProvider.overrideWith((ref) async => rows),
      ],
      child: MaterialApp.router(
        localizationsDelegates: AppLocales.delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  final l10n = AppLocalizationsUk();

  testWidgets('overdue, soon and later, each under its heading', (
    tester,
  ) async {
    await _pump(tester, [
      _row('r1', 'Котел', 'Будинок', _day(-3)),
      _row('r2', 'Ворота', 'Гараж', _day(5)),
      _row('r3', 'Страховка', 'Будинок', _day(90)),
    ]);

    double top(String text) => tester.getTopLeft(find.text(text)).dy;

    expect(top(l10n.remindersOverdue), lessThan(top('Котел')));
    expect(top('Котел'), lessThan(top(l10n.remindersSoon)));
    expect(top(l10n.remindersSoon), lessThan(top('Ворота')));
    expect(top('Ворота'), lessThan(top(l10n.remindersLater)));
    expect(top(l10n.remindersLater), lessThan(top('Страховка')));
  });

  testWidgets('a group with nothing in it has no heading', (tester) async {
    await _pump(tester, [_row('r3', 'Страховка', 'Будинок', _day(90))]);

    expect(find.text(l10n.remindersLater), findsOneWidget);
    expect(find.text(l10n.remindersOverdue), findsNothing);
    expect(find.text(l10n.remindersSoon), findsNothing);
  });

  testWidgets('a row names its object before the date', (tester) async {
    final dueOn = _day(90);
    await _pump(tester, [_row('r3', 'Страховка', 'Будинок', dueOn)]);

    expect(find.text('Будинок · ${dueOn.asShortDate}'), findsOneWidget);
  });

  testWidgets('an object inside another is named with it', (tester) async {
    final dueOn = _day(90);
    await _pump(tester, [
      _row('r1', 'Котел', 'Котельня', dueOn).copyWith(parentLabel: 'Будинок'),
      _row('r2', 'Фільтр', 'Котельня', dueOn).copyWith(parentLabel: 'Дача'),
    ]);

    expect(
      find.text('Будинок › Котельня · ${dueOn.asShortDate}'),
      findsOneWidget,
    );
    expect(find.text('Дача › Котельня · ${dueOn.asShortDate}'), findsOneWidget);
  });

  testWidgets('the menu leads to the object', (tester) async {
    await _pump(tester, [_row('r2', 'Ворота', 'Гараж', _day(5))]);

    await tester.tap(find.text('Ворота'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.reminderComplete), findsOneWidget);

    await tester.tap(find.text(l10n.reminderOpenObject));
    await tester.pumpAndSettle();

    expect(find.text('hub Гараж'), findsOneWidget);
  });

  testWidgets('nothing ahead says where dates are added', (tester) async {
    await _pump(tester, const []);

    expect(find.text(l10n.remindersAheadEmpty), findsOneWidget);
  });
}
