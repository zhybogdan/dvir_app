import 'package:dvir/core/error/failures.dart';
import 'package:dvir/features/Reminders/data/reminder_notifications.dart';
import 'package:dvir/features/Reminders/data/reminder_notifications_local.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

const _channel = MethodChannel('dexterous.com/flutter/local_notifications');

// The plugin casts what `initialize` answers to a bool; the rest answer
// nothing.
Object? _platformDefault(MethodCall call) =>
    call.method == 'initialize' ? true : null;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<MethodCall> calls;
  late Object? Function(MethodCall call) answer;

  setUp(() {
    calls = [];
    answer = _platformDefault;
    // What the app's plugin registrant does on a phone; a test has none.
    FlutterLocalNotificationsPlatform.instance =
        AndroidFlutterLocalNotificationsPlugin();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          calls.add(call);

          return answer(call);
        });
  });

  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null),
  );

  ReminderNotice notice(int id, DateTime at) =>
      ReminderNotice(id: id, at: at, title: 'Страховка', body: 'Будинок');

  Iterable<String> methods() => calls.map((call) => call.method);

  test('starts the plugin once, then clears before it sets', () async {
    final notifications = LocalReminderNotifications();
    final later = DateTime.now().add(const Duration(days: 3));

    await notifications.replaceAll([
      notice(0, later),
    ], channelName: 'Нагадування');
    await notifications.replaceAll(const [], channelName: 'Нагадування');

    expect(methods(), [
      'initialize',
      'createNotificationChannel',
      'cancelAll',
      'zonedSchedule',
      'createNotificationChannel',
      'cancelAll',
    ]);
  });

  // Found on the emulator: the channel kept its Ukrainian name in settings
  // after the app had switched to English.
  test('names the channel again on every call', () async {
    final notifications = LocalReminderNotifications();

    await notifications.replaceAll(const [], channelName: 'Нагадування');
    await notifications.replaceAll(const [], channelName: 'Reminders');

    expect(
      [
        for (final call in calls)
          if (call.method == 'createNotificationChannel')
            (call.arguments as Map<Object?, Object?>)['name'],
      ],
      ['Нагадування', 'Reminders'],
    );
  });

  test('two lists set at once go one after the other', () async {
    final notifications = LocalReminderNotifications();
    final later = DateTime.now().add(const Duration(days: 3));

    await Future.wait([
      notifications.replaceAll([
        notice(0, later),
        notice(1, later),
      ], channelName: 'Нагадування'),
      notifications.replaceAll([notice(0, later)], channelName: 'Нагадування'),
    ]);

    expect(methods(), [
      'initialize',
      'createNotificationChannel',
      'cancelAll',
      'zonedSchedule',
      'zonedSchedule',
      'createNotificationChannel',
      'cancelAll',
      'zonedSchedule',
    ]);
  });

  test('hands the moment over as the same instant in UTC', () async {
    final at = DateTime.now().add(const Duration(days: 3));

    await LocalReminderNotifications().replaceAll([
      notice(7, at),
    ], channelName: 'Нагадування');

    final arguments = calls.last.arguments as Map<Object?, Object?>;
    expect(arguments['id'], 7);
    expect(arguments['title'], 'Страховка');
    expect(arguments['timeZoneName'], 'Etc/UTC');
    expect(
      DateTime.parse('${arguments['scheduledDateTime']}Z'),
      at.toUtc().copyWith(millisecond: 0, microsecond: 0),
    );
  });

  test('a moment already gone is skipped, not thrown', () async {
    await LocalReminderNotifications().replaceAll([
      notice(0, DateTime.now().subtract(const Duration(minutes: 1))),
      notice(1, DateTime.now().add(const Duration(days: 1))),
    ], channelName: 'Нагадування');

    final scheduled = calls.where((call) => call.method == 'zonedSchedule');
    expect(scheduled, hasLength(1));
    expect((scheduled.single.arguments as Map<Object?, Object?>)['id'], 1);
  });

  test(
    'a platform error becomes a failure, and start-up is tried again',
    () async {
      final notifications = LocalReminderNotifications();
      answer = (call) => throw PlatformException(code: 'boom');

      await expectLater(
        notifications.replaceAll(const [], channelName: 'Нагадування'),
        throwsA(isA<UnknownFailure>()),
      );

      answer = _platformDefault;
      await notifications.replaceAll(const [], channelName: 'Нагадування');

      expect(methods(), [
        'initialize',
        'initialize',
        'createNotificationChannel',
        'cancelAll',
      ]);
    },
  );

  test('asks for the permission and reports the answer', () async {
    answer = (call) => call.method == 'requestNotificationsPermission';

    expect(await LocalReminderNotifications().requestPermission(), isTrue);
  });

  test('tells a start by a tap from an ordinary one', () async {
    Object? Function(MethodCall) launchedBy(bool tapped) =>
        (call) => call.method == 'getNotificationAppLaunchDetails'
        ? {'notificationLaunchedApp': tapped}
        : _platformDefault(call);

    answer = launchedBy(true);
    expect(await LocalReminderNotifications().launchedFromNotice(), isTrue);

    answer = launchedBy(false);
    expect(await LocalReminderNotifications().launchedFromNotice(), isFalse);
  });

  test('a tap while the app runs comes out as an event', () async {
    final notifications = LocalReminderNotifications();
    final taps = <void>[];
    notifications.taps.listen(taps.add);
    // The callback is handed over when the plugin starts.
    await notifications.launchedFromNotice();

    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          _channel.name,
          _channel.codec.encodeMethodCall(
            const MethodCall('didReceiveNotificationResponse', {
              'notificationId': 3,
              'notificationResponseType': 0,
            }),
          ),
          (_) {},
        );

    expect(taps, hasLength(1));
  });
}
