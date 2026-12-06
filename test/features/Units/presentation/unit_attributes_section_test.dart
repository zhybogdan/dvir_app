import 'package:dvir/core/config/app_locales.dart';
import 'package:dvir/features/Members/application/unit_members_controller.dart';
import 'package:dvir/features/Shared/presentation/dv_menu.dart';
import 'package:dvir/features/Units/application/unit_attributes_controller.dart';
import 'package:dvir/features/Units/domain/models/unit_attribute.dart';
import 'package:dvir/features/Units/presentation/components/unit_attributes_section.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:dvir/l10n/app_localizations_uk.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// The rule is covered in unit_keeper_test. What is checked here is the other
// half: that the section asks it, and offers only what the answer allows. A
// tenant handed an "Add" button ends at a refusal from the database, and no
// amount of testing the rule as a function catches that.

const _facts = [
  UnitAttribute(id: 'a1', name: 'Рік побудови', value: '1998'),
  UnitAttribute(id: 'a2', name: 'Поверхів', value: '2'),
  UnitAttribute(id: 'a3', name: 'Матеріал стін', value: 'Цегла'),
];

/// Enough facts to overflow the hub's preview, named so a row can be looked up
/// by its position in the record.
List<UnitAttribute> _many(int count) => [
  for (var index = 0; index < count; index++)
    UnitAttribute(id: 'a$index', name: 'Факт $index', value: '$index'),
];

/// Stands in for the record itself, so the section is tested against a list
/// rather than against Supabase.
class _StubAttributes extends UnitAttributes {
  _StubAttributes(this.attributes);

  final List<UnitAttribute> attributes;

  @override
  Future<List<UnitAttribute>> build(String unitId) async => attributes;
}

Future<void> _pump(
  WidgetTester tester, {
  required bool canEdit,
  List<UnitAttribute> attributes = _facts,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        isUnitKeeperProvider('u1').overrideWithValue(canEdit),
        unitAttributesProvider.overrideWith2(
          (unitId) => _StubAttributes(attributes),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocales.delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // Scrollable, like both places that carry the section: a record long
        // enough to test the cut is longer than a test viewport.
        home: const Scaffold(
          body: SingleChildScrollView(
            child: UnitAttributesSection(unitId: 'u1'),
          ),
        ),
      ),
    ),
  );

  await tester.pump();
}

void main() {
  final l10n = AppLocalizationsUk();

  // The hub reads the record and the record's own screen changes it: "Усі" in
  // the heading rather than a menu on every pair, which is what made five facts
  // read as five settings. Adding stays on the hub, as the card's last row.
  testWidgets('a keeper can add here and change the rest behind "Усі"', (
    tester,
  ) async {
    await _pump(tester, canEdit: true);

    expect(find.text(l10n.unitAttributesAll), findsOneWidget);
    expect(find.text(l10n.unitAttributeAdd), findsOneWidget);
    expect(find.byType(DvMenu), findsNothing);
  });

  testWidgets('a tenant reads the same facts and cannot add one', (
    tester,
  ) async {
    await _pump(tester, canEdit: false);

    expect(find.text('Поверхів'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Цегла'), findsOneWidget);
    expect(find.text(l10n.unitAttributeAdd), findsNothing);
    expect(find.text(l10n.unitAddCta), findsNothing);
    expect(find.byType(DvMenu), findsNothing);
  });

  // An empty record is the state every object starts in, and the one place the
  // section says what it is for.
  testWidgets('an object with nothing written down says so', (tester) async {
    await _pump(tester, canEdit: true, attributes: const []);

    expect(find.text(l10n.unitAttributesEmpty), findsOneWidget);
    // No card yet to carry the add row: the heading offers the first fact.
    expect(find.text(l10n.unitAddCta), findsOneWidget);
    expect(find.text(l10n.unitAttributesAll), findsNothing);
  });

  // The first number is the object card's figure, set larger above the
  // section, and the same number twice on one screen reads as a mistake.
  testWidgets('the first number is left to the card above', (tester) async {
    await _pump(tester, canEdit: false);

    expect(find.text('Рік побудови'), findsNothing);
    expect(find.text('1998'), findsNothing);
  });

  // The hub is a column of sections, and a long record would push the ones
  // below it off the screen.
  testWidgets("a record that fits is shown whole, less the card's figure", (
    tester,
  ) async {
    await _pump(tester, canEdit: true, attributes: _many(5));

    expect(find.text('Факт 0'), findsNothing);
    expect(find.text('Факт 1'), findsOneWidget);
    expect(find.text('Факт 4'), findsOneWidget);
  });

  testWidgets('a longer one is cut, and the rest is one tap away', (
    tester,
  ) async {
    await _pump(tester, canEdit: true, attributes: _many(12));

    expect(find.text('Факт 4'), findsOneWidget);
    expect(find.text('Факт 5'), findsNothing);
    expect(find.text(l10n.unitAttributesAll), findsOneWidget);
  });
}
