import 'package:dvir/app/theme.dart';
import 'package:dvir/features/Shared/presentation/dv_scaffold.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Every screen inside the app lies on the same ground, so it is the scaffold's
// default rather than something each screen remembers. The two places that
// must not get it are pinned as hard as the places that must: the splash,
// whose background has to be the colour the phone already painted, and the
// onboarding, which brings a watermark of its own.

Future<void> _pump(
  WidgetTester tester,
  ThemeData theme, {
  bool ground = true,
  Widget? background,
}) => tester.pumpWidget(
  MaterialApp(
    theme: theme,
    home: DvScaffold(
      ground: ground,
      background: background,
      body: const Text('Мої об’єкти'),
    ),
  ),
);

Iterable<Decoration> _decorations(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(DvScaffold),
        matching: find.byType(DecoratedBox),
      ),
    )
    .map((box) => box.decoration);

void main() {
  testWidgets('a screen in light lies on the ground', (tester) async {
    await _pump(tester, AppTheme.light);

    expect(
      _decorations(tester),
      contains(AppSurfaces.ground(AppTheme.light.colorScheme)),
    );
  });

  testWidgets('in dark the page stays flat', (tester) async {
    await _pump(tester, AppTheme.dark);

    expect(AppSurfaces.ground(AppTheme.dark.colorScheme), isNull);
    expect(
      _decorations(tester).whereType<BoxDecoration>().where(
        (decoration) => decoration.gradient != null,
      ),
      isEmpty,
    );
  });

  testWidgets('the splash keeps the colour the phone painted', (tester) async {
    await _pump(tester, AppTheme.light, ground: false);

    expect(
      _decorations(tester),
      isNot(contains(AppSurfaces.ground(AppTheme.light.colorScheme))),
    );
  });

  testWidgets('a background of its own replaces the ground', (tester) async {
    await _pump(tester, AppTheme.light, background: const SizedBox.expand());

    expect(
      _decorations(tester),
      isNot(contains(AppSurfaces.ground(AppTheme.light.colorScheme))),
    );
  });
}
