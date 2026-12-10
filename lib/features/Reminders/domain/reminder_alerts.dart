import 'package:dvir/features/Reminders/domain/models/object_reminder.dart';
import 'package:dvir/features/Reminders/domain/types/reminder_alert_kind.dart';

/// One notification to put on the phone's clock.
class ReminderAlert {
  const ReminderAlert({
    required this.id,
    required this.at,
    required this.kind,
    required this.reminder,
  });

  /// Its place in the plan, not a key of the reminder: every rebuild cancels
  /// all of them first, so an id never has to mean the same thing twice.
  final int id;

  /// In the phone's zone.
  final DateTime at;
  final ReminderAlertKind kind;
  final ObjectReminder reminder;
}

/// Which notifications the open reminders want, nearest first.
///
/// Each gets two: on the first day of its lead and on the day itself, both
/// at [hour]. A moment already gone is dropped, not moved: an overdue one is
/// what «Скоро» and the line on the home screen are for, and a notification
/// about it every morning would be a nag. A lead of zero days would land both
/// on one moment, so that one gets the day only.
abstract final class ReminderAlerts {
  static const int hour = 10;

  /// Samsung refuses an app more than 500 alarms. The nearest few dozen are
  /// enough, since every start of the app plans again from the database.
  static const int limit = 60;

  static List<ReminderAlert> plan(
    List<ObjectReminder> reminders,
    DateTime now,
  ) {
    final moments = <(DateTime, ReminderAlertKind, ObjectReminder)>[
      for (final one in reminders)
        if (one.reminder.doneAt == null && one.reminder.pausedAt == null) ...[
          if (one.reminder.leadDays > 0)
            (_at(one, one.reminder.leadDays), ReminderAlertKind.soon, one),
          (_at(one, 0), ReminderAlertKind.due, one),
        ],
    ]..removeWhere((moment) => !moment.$1.isAfter(now));
    moments.sort((a, b) => a.$1.compareTo(b.$1));

    return [
      for (final (index, (at, kind, one)) in moments.take(limit).indexed)
        ReminderAlert(id: index, at: at, kind: kind, reminder: one),
    ];
  }

  // The stored day is a UTC midnight that only names a date; the hour is the
  // phone's own. A day count past the start of a month is normalised by
  // DateTime itself.
  static DateTime _at(ObjectReminder one, int daysBefore) {
    final day = one.reminder.dueOn;

    return DateTime(day.year, day.month, day.day - daysBefore, hour);
  }
}
