import 'package:dvir/core/config/app_locales.dart';
import 'package:dvir/features/Reminders/domain/due_summary.dart';
import 'package:dvir/features/Reminders/presentation/components/due_signal.dart';
import 'package:dvir/features/Shared/presentation/dv_icon_badge.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:dvir/l10n/app_localizations_uk.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

// The line's colour follows the worst of what is due, and the line opens
// «Скоро».

Future<ColorScheme> _pump(WidgetTester tester, DueSummary summary) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) =>
            Scaffold(body: DueSignal(summary: summary)),
      ),
      GoRoute(
        path: '/soon',
        builder: (context, state) => const Text('soon screen'),
      ),
    ],
  );

  await tester.pumpWidget(
    MaterialApp.router(
      localizationsDelegates: AppLocales.delegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
  await tester.pump();

  return Theme.of(tester.element(find.byType(DueSignal))).colorScheme;
}

void main() {
  final l10n = AppLocalizationsUk();

  testWidgets('overdue is counted first and turns the mark red', (
    tester,
  ) async {
    final scheme = await _pump(
      tester,
      const DueSummary(overdue: 1, soon: 2, titles: ['Котел', 'Ворота']),
    );

    expect(
      find.text('${l10n.dueOverdueCount(1)} · ${l10n.dueSoonCount(2)}'),
      findsOneWidget,
    );
    expect(find.text('Котел, Ворота'), findsOneWidget);
    final badge = tester.widget<DvIconBadge>(find.byType(DvIconBadge));
    expect(badge.alarm?.fill, scheme.error);
  });

  testWidgets('only soon keeps the primary colour', (tester) async {
    final scheme = await _pump(
      tester,
      const DueSummary(overdue: 0, soon: 1, titles: ['Ворота']),
    );

    expect(find.text(l10n.dueSoonCount(1)), findsOneWidget);
    final badge = tester.widget<DvIconBadge>(find.byType(DvIconBadge));
    expect(badge.alarm?.fill, scheme.primary);
  });

  testWidgets('a tap opens «Скоро»', (tester) async {
    await _pump(
      tester,
      const DueSummary(overdue: 0, soon: 1, titles: ['Ворота']),
    );

    await tester.tap(find.byType(DueSignal));
    await tester.pumpAndSettle();

    expect(find.text('soon screen'), findsOneWidget);
  });

  test('the overdue count takes the Ukrainian plural forms', () {
    expect(l10n.dueOverdueCount(1), '1 прострочене');
    expect(l10n.dueOverdueCount(3), '3 прострочені');
    expect(l10n.dueOverdueCount(5), '5 прострочених');
  });
}
