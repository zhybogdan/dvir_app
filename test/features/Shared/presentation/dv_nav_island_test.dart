import 'package:dvir/app/theme.dart';
import 'package:dvir/features/Shared/presentation/dv_nav_island.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// The chosen tab is the loudest thing on the bar: an ink pill with the glyph
// in the page's colour. Ink and page swap in dark, and a hand-picked black or
// white here would leave one of the two themes with a glyph it cannot see.

const _items = <DvNavItem>[
  (icon: Icons.home_outlined, label: 'Об’єкти'),
  (icon: Icons.description_outlined, label: 'Документи'),
];

Future<void> _pump(WidgetTester tester, ThemeData theme) => tester.pumpWidget(
  MaterialApp(
    theme: theme,
    home: Scaffold(
      body: Center(
        child: DvNavIsland(items: _items, selectedIndex: 0, onSelected: (_) {}),
      ),
    ),
  ),
);

Color? _glyph(WidgetTester tester, IconData icon) =>
    tester.widget<Icon>(find.byIcon(icon)).color;

Iterable<Color?> _pills(WidgetTester tester) => tester
    .widgetList<Container>(
      find.descendant(
        of: find.byType(DvNavIsland),
        matching: find.byType(Container),
      ),
    )
    .map((container) => container.decoration)
    .whereType<ShapeDecoration>()
    .map((decoration) => decoration.color);

void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    testWidgets('in $name the chosen tab is an ink pill', (tester) async {
      await _pump(tester, theme);
      await tester.pumpAndSettle();
      final scheme = theme.colorScheme;

      expect(_pills(tester), contains(scheme.onSurface));
      expect(_glyph(tester, Icons.home_outlined), scheme.surface);
      expect(
        _glyph(tester, Icons.description_outlined),
        scheme.onSurfaceVariant,
      );
    });
  }
}
