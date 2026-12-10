import 'package:dvir/app/icons.dart';
import 'package:dvir/core/config/app_locales.dart';
import 'package:dvir/features/Contacts/application/contacts_controller.dart';
import 'package:dvir/features/Contacts/domain/models/contact.dart';
import 'package:dvir/features/Contacts/presentation/components/contacts_section.dart';
import 'package:dvir/features/Members/application/unit_members_controller.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/features/Shared/presentation/dv_card_list.dart';
import 'package:dvir/features/Shared/presentation/dv_menu.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:dvir/l10n/app_localizations_uk.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Writing is `is_unit_keeper` and reading is `is_unit_member` (`0011`), which
// the database enforces on its own. What it cannot do is stop the app offering
// a tenant a button that ends at a refusal — and a tenant must still be able to
// call the plumber, which is the whole point of the list.

const _scope = ScopeRef.unit('u1');

Contact _contact(int index) =>
    Contact(id: 'c$index', name: 'Контакт $index', phone: '+3806712345$index');

List<Contact> _many(int count) => [
  for (var index = 0; index < count; index++) _contact(index),
];

Future<void> _pump(
  WidgetTester tester, {
  required bool canEdit,
  List<Contact>? contacts,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        isUnitKeeperProvider('u1').overrideWithValue(canEdit),
        contactsProvider(
          _scope,
        ).overrideWith((ref) async => contacts ?? _many(2)),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocales.delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: SingleChildScrollView(child: ContactsSection(unitId: 'u1')),
        ),
      ),
    ),
  );

  await tester.pump();
}

void main() {
  final l10n = AppLocalizationsUk();

  // A phone on the hub is a name and a call, with no three dots beside it:
  // changing or dropping it sits behind a long press, and what is pinned is
  // that it is still there for a keeper.
  testWidgets('a keeper is offered a way to add, and a menu on a long press', (
    tester,
  ) async {
    await _pump(tester, canEdit: true);

    expect(find.text(l10n.unitAddCta), findsOneWidget);
    expect(find.byType(DvMenu), findsNothing);
    // The handset says what a tap does, for a keeper as much as for anyone.
    expect(find.byIcon(AppIcons.call), findsNWidgets(2));

    await tester.longPress(find.text('Контакт 0'));
    await tester.pumpAndSettle();

    expect(find.text(l10n.editContact), findsOneWidget);
    expect(find.text(l10n.deleteContact), findsOneWidget);
  });

  testWidgets('a tenant reads the same numbers and is offered no menu', (
    tester,
  ) async {
    await _pump(tester, canEdit: false);

    expect(find.text('Контакт 0'), findsOneWidget);
    expect(find.text(l10n.unitAddCta), findsNothing);
    expect(find.byIcon(AppIcons.call), findsNWidgets(2));

    // Asked of the widget rather than acted out: a long press with nothing
    // bound to it falls through to a tap, and a tap dials.
    final rows = tester.widgetList<InkWell>(find.byType(InkWell));
    expect(rows, isNotEmpty);
    expect(rows.every((row) => row.onLongPress == null), isTrue);
  });

  testWidgets('an object with no numbers says what belongs here', (
    tester,
  ) async {
    await _pump(tester, canEdit: true, contacts: const []);

    expect(find.text(l10n.contactsEmpty), findsOneWidget);
  });

  testWidgets('a short list is shown whole, with no way out', (tester) async {
    await _pump(tester, canEdit: true, contacts: _many(contactsPreview));

    expect(find.textContaining('Показати всі'), findsNothing);
  });

  testWidgets('a longer one is cut, and the rest is one tap away', (
    tester,
  ) async {
    await _pump(tester, canEdit: true, contacts: _many(8));

    expect(find.text('Контакт 4'), findsOneWidget);
    expect(find.text('Контакт 5'), findsNothing);
    expect(find.text(l10n.contactsShowAll(8)), findsOneWidget);
  });

  // The phones are lines of one card, and the way to the rest is its last
  // line rather than a link under it.
  testWidgets('the numbers and the way on share one card', (tester) async {
    await _pump(tester, canEdit: true, contacts: _many(8));

    Finder inCard(String text) =>
        find.descendant(of: find.byType(DvCardList), matching: find.text(text));

    expect(inCard('Контакт 0'), findsOneWidget);
    expect(inCard(l10n.contactsShowAll(8)), findsOneWidget);
  });
}
