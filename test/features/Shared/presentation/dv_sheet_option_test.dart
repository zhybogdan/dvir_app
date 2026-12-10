import 'package:dvir/app/icons.dart';
import 'package:dvir/app/theme.dart';
import 'package:dvir/features/Shared/presentation/dv_sheet_option.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// What ends a row is what tells the two kinds of sheet apart: an arrow says
// "this leads somewhere", a tick says "this is what you have now". A row that
// shows both, or a tick on every row, says neither.

Future<void> _pump(WidgetTester tester, List<Widget> rows) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: Column(children: rows)),
    ),
  );
}

void main() {
  testWidgets('a door ends in an arrow and says when to take it', (
    tester,
  ) async {
    var tapped = false;
    await _pump(tester, [
      DvSheetOption(
        icon: AppIcons.sourceCamera,
        label: 'Камера',
        hint: 'Документ у руках',
        onTap: () => tapped = true,
      ),
    ]);

    expect(find.text('Документ у руках'), findsOneWidget);
    expect(find.byIcon(AppIcons.forward), findsOneWidget);
    expect(find.byIcon(AppIcons.selected), findsNothing);

    await tester.tap(find.text('Камера'));
    expect(tapped, isTrue);
  });

  testWidgets('in a set, only the current choice carries a tick', (
    tester,
  ) async {
    await _pump(tester, [
      DvSheetOption(label: 'Власник', selected: true, onTap: () {}),
      DvSheetOption(label: 'Орендар', selected: false, onTap: () {}),
    ]);

    expect(find.byIcon(AppIcons.selected), findsOneWidget);
    expect(find.byIcon(AppIcons.forward), findsNothing);
  });
}
