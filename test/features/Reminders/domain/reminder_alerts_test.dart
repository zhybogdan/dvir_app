import 'package:dvir/features/Reminders/domain/models/object_reminder.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/domain/reminder_alerts.dart';
import 'package:dvir/features/Reminders/domain/types/reminder_alert_kind.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:flutter_test/flutter_test.dart';

// Noon: past the hour the notifications go off, so the day itself is gone.
final _now = DateTime(2027, 3, 15, 12);

ObjectReminder _row(
  String title,
  DateTime dueOn, {
  int lead = 30,
  DateTime? doneAt,
  DateTime? pausedAt,
}) => ObjectReminder(
  scope: const ScopeRef.unit('u1'),
  objectLabel: 'Будинок',
  reminder: Reminder(
    id: title,
    title: title,
    dueOn: dueOn,
    leadDays: lead,
    doneAt: doneAt,
    pausedAt: pausedAt,
  ),
);

List<(DateTime, ReminderAlertKind, String)> _plan(List<ObjectReminder> rows) =>
    [
      for (final alert in ReminderAlerts.plan(rows, _now))
        (alert.at, alert.kind, alert.reminder.reminder.title),
    ];

void main() {
  test('the first day of the lead and the day itself, at ten', () {
    expect(_plan([_row('Страховка', DateTime.utc(2027, 6, 1))]), [
      (DateTime(2027, 5, 2, 10), ReminderAlertKind.soon, 'Страховка'),
      (DateTime(2027, 6, 1, 10), ReminderAlertKind.due, 'Страховка'),
    ]);
  });

  test('a lead that has begun leaves only the day', () {
    expect(_plan([_row('Котел', DateTime.utc(2027, 3, 20))]), [
      (DateTime(2027, 3, 20, 10), ReminderAlertKind.due, 'Котел'),
    ]);
  });

  test('nothing for a day already gone, today past ten included', () {
    expect(_plan([_row('Фільтр', DateTime.utc(2027, 3, 15))]), isEmpty);
    expect(_plan([_row('Лічильник', DateTime.utc(2027, 1, 10))]), isEmpty);
  });

  test('today before ten still rings', () {
    final alerts = ReminderAlerts.plan([
      _row('Фільтр', DateTime.utc(2027, 3, 15)),
    ], DateTime(2027, 3, 15, 8));

    expect(alerts.single.at, DateTime(2027, 3, 15, 10));
  });

  test('a lead of zero days rings once', () {
    expect(_plan([_row('Ворота', DateTime.utc(2027, 4, 1), lead: 0)]), [
      (DateTime(2027, 4, 1, 10), ReminderAlertKind.due, 'Ворота'),
    ]);
  });

  test('a lead across months and years lands on the right day', () {
    expect(
      ReminderAlerts.plan([
        _row('Повірка', DateTime.utc(2028, 1, 10), lead: 90),
      ], _now).first.at,
      DateTime(2027, 10, 12, 10),
    );
  });

  test('done and paused ones are left alone', () {
    final later = DateTime.utc(2027, 6, 1);

    expect(
      _plan([
        _row('Разове', later, doneAt: DateTime.utc(2027, 3, 1)),
        _row('Пауза', later, pausedAt: DateTime.utc(2027, 3, 1)),
      ]),
      isEmpty,
    );
  });

  test('nearest first across reminders, numbered in that order', () {
    final alerts = ReminderAlerts.plan([
      _row('Далеко', DateTime.utc(2027, 9, 1), lead: 7),
      _row('Близько', DateTime.utc(2027, 4, 1), lead: 7),
    ], _now);

    expect(
      [for (final alert in alerts) alert.reminder.reminder.title],
      ['Близько', 'Близько', 'Далеко', 'Далеко'],
    );
    expect([for (final alert in alerts) alert.id], [0, 1, 2, 3]);
  });

  test('stops at the limit, keeping the nearest', () {
    final alerts = ReminderAlerts.plan([
      for (int day = 1; day <= ReminderAlerts.limit; day++)
        _row('R$day', DateTime.utc(2028, 1, day), lead: 0),
      _row('Найближче', DateTime.utc(2027, 4, 1), lead: 0),
    ], _now);

    expect(alerts, hasLength(ReminderAlerts.limit));
    expect(alerts.first.reminder.reminder.title, 'Найближче');
  });
}
