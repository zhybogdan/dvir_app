import 'package:dvir/core/config/app_capabilities.dart';
import 'package:dvir/core/config/app_locales.dart';
import 'package:dvir/features/Home/application/my_scopes_controller.dart';
import 'package:dvir/features/Home/domain/models/scope_summary.dart';
import 'package:dvir/features/Home/presentation/screens/scopes_screen.dart';
import 'package:dvir/features/Reminders/application/reminders_controller.dart';
import 'package:dvir/features/Reminders/domain/models/object_reminder.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/presentation/components/due_signal.dart';
import 'package:dvir/features/Shared/domain/types/member_status.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/features/Units/domain/models/unit.dart';
import 'package:dvir/features/Units/domain/models/unit_membership.dart';
import 'package:dvir/features/Units/domain/types/unit_role.dart';
import 'package:dvir/features/Units/domain/types/unit_type.dart';
import 'package:dvir/features/Units/presentation/unit_type_l10n.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:dvir/l10n/app_localizations_uk.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// The list holds what stands on its own. What stands inside is counted on its
// parent's card and not drawn as a card of its own — a house with eight rooms
// was eight indented rows of noise. The folding rule itself, including the
// tenant whose only flat must not vanish, is pinned in scope_arrangement_test;
// what is pinned here is that the screen draws what the rule decided.

ScopeSummary _unit(
  String id,
  String label, {
  UnitType type = UnitType.house,
  String? parentId,
  String? city,
  String? address,
  ScopeCounts? counts,
}) => ScopeSummary.unit(
  membership: UnitMembership(
    id: 'um-$id',
    unitId: id,
    userId: 'me',
    role: UnitRole.owner,
    status: MemberStatus.active,
  ),
  unit: Unit(
    id: id,
    label: label,
    type: type,
    parentId: parentId,
    city: city,
    address: address,
  ),
  counts: counts,
);

Future<void> _pump(
  WidgetTester tester,
  List<ScopeSummary> scopes, {
  AppCapabilities capabilities = const AppCapabilities.connected(),
  List<ObjectReminder>? reminders,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appCapabilitiesProvider.overrideWithValue(capabilities),
        // Left alone, the list fails as the connected build's does: it has no
        // reminders to read.
        if (reminders != null)
          openRemindersProvider.overrideWith((ref) async => reminders),
        myScopesProvider.overrideWith(
          (ref) async => (userId: 'me', scopes: scopes),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocales.delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ScopesScreen(),
      ),
    ),
  );

  await tester.pump();
}

void main() {
  final l10n = AppLocalizationsUk();

  // Nothing created yet is the first minute of the app, not an error state:
  // the screen that would be blank carries the two moves a person can make.
  // Restoring is one of them only where the records live on the phone — with
  // an account behind them there is nothing to put back from a file.
  testWidgets('with nothing yet, the list invites instead of showing blank', (
    tester,
  ) async {
    await _pump(tester, [], capabilities: const AppCapabilities.onDevice());

    expect(find.text(l10n.scopesEmptyLead), findsOneWidget);
    expect(find.text(l10n.scopesEmptyCreate), findsOneWidget);
    expect(find.text(l10n.scopesEmptyRestore), findsOneWidget);
  });

  testWidgets('a build with an account is not offered a copy to restore', (
    tester,
  ) async {
    await _pump(tester, []);

    expect(find.text(l10n.scopesEmptyCreate), findsOneWidget);
    expect(find.text(l10n.scopesEmptyRestore), findsNothing);
  });

  testWidgets('the invitation goes the moment there is an object', (
    tester,
  ) async {
    await _pump(tester, [
      _unit('h', 'Дім', counts: (documents: 0, attributes: 0)),
    ]);

    expect(find.text(l10n.scopesEmptyLead), findsNothing);
  });

  testWidgets('an object inside another is counted, not drawn', (tester) async {
    await _pump(tester, [
      _unit('h', 'Дім на Садовій', counts: (documents: 3, attributes: 5)),
      _unit(
        'g',
        'Гараж',
        type: UnitType.garage,
        parentId: 'h',
        counts: (documents: 0, attributes: 0),
      ),
    ]);

    expect(find.text('Дім на Садовій'), findsOneWidget);
    expect(find.text('Гараж'), findsNothing);
    expect(
      find.text(
        '${l10n.scopePapers(3)} · ${l10n.scopeFacts(5)} · '
        '${l10n.scopeInside(1)}',
      ),
      findsOneWidget,
    );
  });

  // On a new object the zeros are the invitation, so they are printed; the
  // count of what is inside appears only when there is something.
  testWidgets('a new object says it holds nothing yet', (tester) async {
    await _pump(tester, [
      _unit('h', 'Дім', counts: (documents: 0, attributes: 0)),
    ]);

    expect(
      find.text('${l10n.scopePapers(0)} · ${l10n.scopeFacts(0)}'),
      findsOneWidget,
    );
  });

  // The region in front of the street pushed the house number onto a line of
  // its own; in one household's list the street is what tells places apart.
  testWidgets('a card names the street, and the city only without one', (
    tester,
  ) async {
    await _pump(tester, [
      _unit(
        'h',
        'Дім на Садовій',
        city: 'Київська обл.',
        address: 'вул. Садова, 14',
      ),
      _unit('f', 'Квартира', type: UnitType.apartment, city: 'Львів'),
    ]);

    final house = UnitType.house.label(l10n);
    final flat = UnitType.apartment.label(l10n);

    expect(find.text('$house · вул. Садова, 14'), findsOneWidget);
    expect(find.text('$flat · Львів'), findsOneWidget);
  });

  group('the line of what is due', () {
    final today = DateTime.now();
    ObjectReminder due(String title, int daysFromToday) => ObjectReminder(
      scope: const ScopeRef.unit('h'),
      objectLabel: 'Дім',
      reminder: Reminder(
        id: title,
        title: title,
        dueOn: DateTime.utc(today.year, today.month, today.day + daysFromToday),
      ),
    );
    final house = [_unit('h', 'Дім')];

    testWidgets('stands over the objects, which are then named', (
      tester,
    ) async {
      await _pump(tester, house, reminders: [due('Котел', -3)]);
      await tester.pump();

      expect(find.text(l10n.dueOverdueCount(1)), findsOneWidget);
      expect(find.text(l10n.scopesUnits), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(l10n.dueOverdueCount(1))).dy,
        lessThan(tester.getTopLeft(find.text('Дім')).dy),
      );
    });

    testWidgets('is not there while nothing is within its lead', (
      tester,
    ) async {
      await _pump(tester, house, reminders: [due('Страховка', 90)]);
      await tester.pump();

      expect(find.byType(DueSignal), findsNothing);
      expect(find.text(l10n.scopesUnits), findsNothing);
    });

    testWidgets('is not there in a build without reminders', (tester) async {
      await _pump(tester, house);
      await tester.pump();

      expect(find.byType(DueSignal), findsNothing);
      expect(find.text('Дім'), findsOneWidget);
    });
  });

  test('the counts take the Ukrainian plural forms', () {
    expect(l10n.scopePapers(1), '1 документ');
    expect(l10n.scopePapers(3), '3 документи');
    expect(l10n.scopePapers(12), '12 документів');
    expect(l10n.scopeFacts(21), '21 факт');
    expect(l10n.scopeFacts(0), '0 фактів');
  });
}
