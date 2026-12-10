import 'dart:async';

import 'package:dvir/app/routes.dart';
import 'package:dvir/core/config/app_capabilities.dart';
import 'package:dvir/core/config/app_locales.dart';
import 'package:dvir/features/Home/application/my_scopes_controller.dart';
import 'package:dvir/features/Home/domain/models/scope_summary.dart';
import 'package:dvir/features/Home/presentation/screens/scopes_screen.dart';
import 'package:dvir/features/Reminders/application/notice_tap_controller.dart';
import 'package:dvir/features/Reminders/application/reminders_controller.dart';
import 'package:dvir/features/Reminders/data/reminder_notifications.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A phone whose notifications are tapped when the test says so.
class _Phone implements ReminderNotifications {
  _Phone({this.launched = false});

  final bool launched;
  final StreamController<void> tapped = StreamController.broadcast();
  int asked = 0;

  @override
  Future<void> replaceAll(
    List<ReminderNotice> notices, {
    required String channelName,
  }) async {}

  @override
  Future<bool> requestPermission() async {
    asked++;

    return true;
  }

  @override
  Future<bool> launchedFromNotice() async => launched;

  @override
  Stream<void> get taps => tapped.stream;
}

void main() {
  group('the flag', () {
    test('rises on a tap and stays up until cleared', () async {
      final phone = _Phone();
      final container = ProviderContainer(
        overrides: [reminderNotificationsProvider.overrideWithValue(phone)],
      );
      addTearDown(container.dispose);
      container.listen(noticeTapProvider, (_, _) {});
      expect(container.read(noticeTapProvider), isFalse);

      phone.tapped.add(null);
      await pumpEventQueue();
      expect(container.read(noticeTapProvider), isTrue);

      container.read(noticeTapProvider.notifier).clear();
      expect(container.read(noticeTapProvider), isFalse);
    });

    test('is up from the start when a tap started the app', () async {
      final container = ProviderContainer(
        overrides: [
          reminderNotificationsProvider.overrideWithValue(
            _Phone(launched: true),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(noticeTapProvider, (_, _) {});

      await pumpEventQueue();

      expect(container.read(noticeTapProvider), isTrue);
    });
  });

  group('the home screen', () {
    Future<GoRouter> pump(WidgetTester tester, _Phone phone) async {
      final router = GoRouter(
        initialLocation: AppRoutes.home,
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const ScopesScreen(),
          ),
          GoRoute(
            path: AppRoutes.soon,
            builder: (context, state) => const Text('soon'),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appCapabilitiesProvider.overrideWithValue(
              const AppCapabilities.onDevice(),
            ),
            reminderNotificationsProvider.overrideWithValue(phone),
            openRemindersProvider.overrideWith((ref) async => const []),
            myScopesProvider.overrideWith(
              (ref) async => (userId: 'me', scopes: const <ScopeSummary>[]),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocales.delegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();

      return router;
    }

    testWidgets('a tap while it is open opens «Скоро»', (tester) async {
      final phone = _Phone();
      await pump(tester, phone);
      expect(find.text('soon'), findsNothing);

      phone.tapped.add(null);
      await tester.pumpAndSettle();

      expect(find.text('soon'), findsOneWidget);
    });

    testWidgets('a tap that started the app opens «Скоро» once', (
      tester,
    ) async {
      final router = await pump(tester, _Phone(launched: true));

      expect(find.text('soon'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('soon'), findsNothing);
    });
  });
}
