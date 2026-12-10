import 'package:dvir/app/theme.dart';
import 'package:dvir/features/Shared/presentation/dv_card_list.dart';
import 'package:dvir/features/Shared/presentation/dv_divider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// The hairlines are what make lines in one card read as separate lines, and
// one too many — above the first, or under a footer that is not there — is
// the kind of thing nobody sees until it is on every object.

Future<void> _pump(
  WidgetTester tester,
  List<String> lines, {
  Widget? footer,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: DvCardList(
          footer: footer,
          children: [for (final line in lines) Text(line)],
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('a hairline between lines, none around them', (tester) async {
    await _pump(tester, ['Площа', 'Поверховість', 'Рік побудови']);

    expect(find.byType(DvDivider), findsNWidgets(2));
  });

  testWidgets('the footer is the last line, under its own hairline', (
    tester,
  ) async {
    await _pump(tester, ['Площа'], footer: const Text('Додати факт'));

    expect(find.byType(DvDivider), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Додати факт')).dy,
      greaterThan(tester.getTopLeft(find.text('Площа')).dy),
    );
  });

  testWidgets('a footer alone has nothing to be divided from', (tester) async {
    await _pump(tester, const [], footer: const Text('Додати факт'));

    expect(find.byType(DvDivider), findsNothing);
  });
}
