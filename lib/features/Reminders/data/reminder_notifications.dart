import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reminder_notifications.g.dart';

/// One notification as the phone shows it, worded already.
class ReminderNotice {
  const ReminderNotice({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
  });

  final int id;
  final DateTime at;
  final String title;
  final String body;
}

/// The phone's own clock for reminders (Base).
///
/// A data source of its own, like `BackupFileSaver`, because it talks to a
/// platform plugin and what plans the notifications has to be testable
/// without one.
abstract interface class ReminderNotifications {
  /// Cancels every notification this app has set and sets [notices] instead.
  ///
  /// [channelName] is what the phone's settings list them under, and is passed
  /// each time because the app's language can change between two calls.
  Future<void> replaceAll(
    List<ReminderNotice> notices, {
    required String channelName,
  });

  /// True when notifications may be shown. Asks only where the phone has
  /// something to ask: Android 13 and later.
  Future<bool> requestPermission();

  /// True when this run of the app was started by tapping one.
  Future<bool> launchedFromNotice();

  /// One event for each tap on one while the app is running.
  Stream<void> get taps;
}

/// Sets nothing: the default for a build with no reminders.
///
/// Silent rather than throwing like `remindersRepository`, because a
/// notification is a bonus on top of what the screens show, never the record
/// itself, and nothing should fail for want of one.
class SilentReminderNotifications implements ReminderNotifications {
  const SilentReminderNotifications();

  @override
  Future<void> replaceAll(
    List<ReminderNotice> notices, {
    required String channelName,
  }) async {}

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<bool> launchedFromNotice() async => false;

  @override
  Stream<void> get taps => const Stream.empty();
}

/// `main_unit.dart` overrides it with the plugin.
@Riverpod(keepAlive: true)
ReminderNotifications reminderNotifications(Ref ref) =>
    const SilentReminderNotifications();
