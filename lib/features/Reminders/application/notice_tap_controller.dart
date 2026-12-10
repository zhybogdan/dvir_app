import 'dart:async';

import 'package:dvir/core/error/failures.dart';
import 'package:dvir/features/Reminders/data/reminder_notifications.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_tap_controller.g.dart';

/// Whether a tap on a reminder notification is still waiting to open «Скоро».
///
/// A flag to clear rather than an event: a tap that started the app arrives
/// while the splash is still up, and has to be there once the home screen,
/// which answers it, is.
///
/// The home screen is what reads this first, so the flag can only rise after
/// its listener is in place, and no answer is ever missed.
@Riverpod(keepAlive: true)
class NoticeTap extends _$NoticeTap {
  @override
  bool build() {
    final notifications = ref.watch(reminderNotificationsProvider);
    final taps = notifications.taps.listen((_) => state = true);
    ref.onDispose(taps.cancel);
    unawaited(_checkLaunch(notifications));

    return false;
  }

  void clear() => state = false;

  Future<void> _checkLaunch(ReminderNotifications notifications) async {
    try {
      final launched = await notifications.launchedFromNotice();
      if (launched && ref.mounted) state = true;
    } on Failure {
      // Logged by the data source; the app simply opens where it always does.
    }
  }
}
