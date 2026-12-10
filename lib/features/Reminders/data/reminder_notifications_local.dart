import 'dart:async';

import 'package:dvir/core/error/failures.dart';
import 'package:dvir/core/logging/app_logger.dart';
import 'package:dvir/features/Reminders/data/reminder_notifications.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// flutter_local_notifications on the device (Impl).
///
/// Every moment is handed over in UTC. The plugin wants a zone, and naming
/// the phone's own would need the timezone database and a plugin to read the
/// zone's name; an instant in UTC rings at the same moment, and the hour of
/// the phone was already chosen when the moment was made.
class LocalReminderNotifications implements ReminderNotifications {
  LocalReminderNotifications([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  /// res/drawable/ic_notification.xml, kept from the shrinker by
  /// res/raw/keep.xml: it is named here as a string, which the shrinker cannot
  /// follow.
  static const _icon = 'ic_notification';
  static const _channelId = 'reminders';

  final FlutterLocalNotificationsPlugin _plugin;

  // Lives as long as the app: the plugin keeps the one callback it was
  // started with, so there is nothing to close and nothing to restart.
  final StreamController<void> _taps = StreamController.broadcast();

  // Started on first use rather than at start-up: a plugin that fails to
  // come up must cost the notifications, not the app.
  Future<void>? _ready;

  // The tail of the calls still running. Two lists set at once would
  // interleave, and ids the later one does not use would survive from the
  // earlier; one after the other, the later one simply wins.
  Future<void> _last = Future.value();

  @override
  Future<void> replaceAll(
    List<ReminderNotice> notices, {
    required String channelName,
  }) {
    final run = _last.then((_) => _replace(notices, channelName));
    _last = run.then<void>((_) {}, onError: (_) {});

    return run;
  }

  Future<void> _replace(List<ReminderNotice> notices, String channelName) =>
      _guard(() async {
        await _ensureReady();
        // Asked for by name every time: the plugin makes the channel only
        // when it is missing, so its name would stay in the language of the
        // first notification. Asked for again, Android renames it and keeps
        // whatever the person changed about it.
        await _android?.createNotificationChannel(
          AndroidNotificationChannel(_channelId, channelName),
        );
        await _plugin.cancelAll();

        final details = NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            channelName,
            icon: _icon,
          ),
        );
        final now = DateTime.now();
        for (final notice in notices) {
          // The plugin throws on a moment already gone, and one that slipped
          // past between planning and here would cost all the ones after it.
          if (!notice.at.isAfter(now)) continue;

          await _plugin.zonedSchedule(
            id: notice.id,
            scheduledDate: tz.TZDateTime.from(notice.at, tz.UTC),
            notificationDetails: details,
            // A day's precision needs no exact alarm, and an exact one needs a
            // permission the person has to grant in settings.
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            title: notice.title,
            body: notice.body,
          );
        }
      });

  @override
  Future<bool> requestPermission() => _guard(() async {
    await _ensureReady();

    return await _android?.requestNotificationsPermission() ?? false;
  });

  @override
  Future<bool> launchedFromNotice() => _guard(() async {
    await _ensureReady();
    final details = await _plugin.getNotificationAppLaunchDetails();

    return details?.didNotificationLaunchApp ?? false;
  });

  @override
  Stream<void> get taps => _taps.stream;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> _ensureReady() => _ready ??= _plugin
      .initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings(_icon),
        ),
        // Which notification was tapped does not matter: every one of them
        // opens the same list of what is due.
        onDidReceiveNotificationResponse: (_) => _taps.add(null),
      )
      .then<void>(
        (_) {},
        // Forgotten on failure, so the next call tries again.
        onError: (Object error, StackTrace stackTrace) {
          _ready = null;
          Error.throwWithStackTrace(error, stackTrace);
        },
      );

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PlatformException catch (error) {
      appLogger.w('Reminder notifications failed: ${error.code}');

      throw const UnknownFailure();
    }
  }
}
