import 'package:dvir/core/config/app_locales.dart';
import 'package:dvir/features/Contacts/application/contacts_controller.dart';
import 'package:dvir/features/Contacts/domain/models/contact.dart';
import 'package:dvir/features/Contacts/presentation/screens/all_contacts_screen.dart';
import 'package:dvir/features/Home/application/my_scopes_controller.dart';
import 'package:dvir/features/Home/domain/models/scope_summary.dart';
import 'package:dvir/features/Shared/domain/types/member_status.dart';
import 'package:dvir/features/Units/domain/models/unit.dart';
import 'package:dvir/features/Units/domain/models/unit_membership.dart';
import 'package:dvir/features/Units/domain/types/unit_role.dart';
import 'package:dvir/features/Units/domain/types/unit_type.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:dvir/l10n/app_localizations_uk.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// A number belongs to an object that stands on its own, and the tab lists
// every object's — so adding from the tab asks which, and skips the question
// when there is only one answer. Which objects are offered, and in what
// order, is pinned in writable_objects_test; what is pinned here is the way
// to the sheet.

ScopeSummary _unit(
  String id,
  String label, {
  String? parentId,
  UnitRole role = UnitRole.owner,
}) => ScopeSummary.unit(
  membership: UnitMembership(
    id: 'um-$id',
    unitId: id,
    userId: 'me',
    role: role,
    status: MemberStatus.active,
  ),
  unit: Unit(id: id, label: label, type: UnitType.house, parentId: parentId),
);

Future<void> _pump(WidgetTester tester, List<ScopeSummary> scopes) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        myScopesProvider.overrideWith(
          (ref) async => (userId: 'me', scopes: scopes),
        ),
        contactsProvider.overrideWith((ref, scope) async => const <Contact>[]),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocales.delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AllContactsScreen(),
      ),
    ),
  );

  await tester.pumpAndSettle();
}

void main() {
  final l10n = AppLocalizationsUk();

  testWidgets('one object: the plus opens the number sheet straight away', (
    tester,
  ) async {
    await _pump(tester, [_unit('house', 'Будинок на Садовій')]);

    await tester.tap(find.byTooltip(l10n.unitAddCta));
    await tester.pumpAndSettle();

    expect(find.text(l10n.objectPickerTitle), findsNothing);
    expect(find.text(l10n.contactAddTitle), findsOneWidget);
  });

  // A number belongs to the house, so the garage inside it is no second
  // answer: one house is still one object to file a number into.
  testWidgets('a house with a garage: straight to the sheet, for the house', (
    tester,
  ) async {
    await _pump(tester, [
      _unit('house', 'Будинок на Садовій'),
      _unit('garage', 'Гараж', parentId: 'house'),
    ]);

    await tester.tap(find.byTooltip(l10n.unitAddCta));
    await tester.pumpAndSettle();

    expect(find.text(l10n.objectPickerTitle), findsNothing);
    expect(find.text(l10n.contactAddTitle), findsOneWidget);
  });

  testWidgets('two houses: asks which, and offers no garage', (tester) async {
    await _pump(tester, [
      _unit('house', 'Будинок на Садовій'),
      _unit('garage', 'Гараж', parentId: 'house'),
      _unit('flat', 'Квартира'),
    ]);

    await tester.tap(find.byTooltip(l10n.unitAddCta));
    await tester.pumpAndSettle();

    expect(find.text(l10n.objectPickerTitle), findsOneWidget);
    expect(find.text('Гараж'), findsNothing);

    await tester.tap(find.text('Квартира'));
    await tester.pumpAndSettle();

    expect(find.text(l10n.contactAddTitle), findsOneWidget);
  });

  testWidgets('nothing this person may write to: no plus at all', (
    tester,
  ) async {
    await _pump(tester, [_unit('flat', 'Квартира', role: UnitRole.tenant)]);

    expect(find.byTooltip(l10n.unitAddCta), findsNothing);
  });
}
