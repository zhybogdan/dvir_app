import 'package:dvir/app/theme.dart';
import 'package:dvir/core/config/app_locales.dart';
import 'package:dvir/features/Units/application/unit_attributes_controller.dart';
import 'package:dvir/features/Units/domain/models/unit.dart';
import 'package:dvir/features/Units/domain/models/unit_attribute.dart';
import 'package:dvir/features/Units/domain/types/unit_type.dart';
import 'package:dvir/features/Units/presentation/components/unit_hero_card.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:dvir/l10n/app_localizations_uk.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// The card says what the object is, and offers the two first moves only when
// the screen asks for them. No number from the record: a year of building set
// large because it happened to be typed first read as noise, and the numbers
// belong together in the record's own card.

const _house = Unit(id: 'u1', label: 'Дім на Садовій', type: UnitType.house);

class _StubAttributes extends UnitAttributes {
  _StubAttributes(this.attributes);

  final List<UnitAttribute> attributes;

  @override
  Future<List<UnitAttribute>> build(String unitId) async => attributes;
}

Future<void> _pump(
  WidgetTester tester, {
  List<UnitAttribute> facts = const [],
  bool actions = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        unitAttributesProvider.overrideWith2(
          (unitId) => _StubAttributes(facts),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocales.delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: UnitHeroCard(unit: _house, actions: actions),
        ),
      ),
    ),
  );

  await tester.pump();
}

void main() {
  final l10n = AppLocalizationsUk();

  testWidgets('names the object and lifts no number out of its record', (
    tester,
  ) async {
    await _pump(
      tester,
      facts: const [
        UnitAttribute(id: 'a1', name: 'Рік побудови', value: '1992'),
        UnitAttribute(id: 'a2', name: 'Площа', value: '102 м²'),
      ],
    );

    expect(find.text('Дім на Садовій'), findsOneWidget);
    expect(find.text('1992'), findsNothing);
    expect(find.text('Рік побудови'), findsNothing);
    expect(find.text('102 м²'), findsNothing);
  });

  testWidgets('offers the two first moves only when asked to', (tester) async {
    await _pump(tester);

    expect(find.text(l10n.unitHeroAddDocument), findsNothing);
    expect(find.text(l10n.unitHeroAddFact), findsNothing);

    await _pump(tester, actions: true);

    expect(find.text(l10n.unitHeroAddDocument), findsOneWidget);
    expect(find.text(l10n.unitHeroAddFact), findsOneWidget);
  });

  // The narrowest phone at the scale the app clamps to, in both themes: the
  // figure is the largest type in the app, and the two buttons share a row.
  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    testWidgets('fits 320dp at the largest text scale, $name', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = AppTextScale.max;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            unitAttributesProvider.overrideWith2(
              (unitId) => _StubAttributes(const [
                UnitAttribute(
                  id: 'a1',
                  name: 'Площа ділянки',
                  value: '1 245 соток',
                ),
              ]),
            ),
          ],
          child: MaterialApp(
            theme: theme,
            localizationsDelegates: AppLocales.delegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: SingleChildScrollView(
                child: UnitHeroCard(
                  unit: Unit(
                    id: 'u1',
                    label: 'Будинок батьків на Садовій вулиці',
                    type: UnitType.house,
                    city: 'Біла Церква',
                    address: 'вул. Садова, 114',
                  ),
                  actions: true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text(l10n.unitHeroAddDocument), findsOneWidget);

      // Found on the emulator: "Docume / nt". A one-word label that wraps
      // breaks inside the word, so each must stay a single line.
      for (final label in [l10n.unitHeroAddDocument, l10n.unitHeroAddFact]) {
        expect(_lineCount(tester, label), 1, reason: label);
      }
    });
  }
}

int _lineCount(WidgetTester tester, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: text.length),
  );

  return {for (final box in boxes) box.top}.length;
}
