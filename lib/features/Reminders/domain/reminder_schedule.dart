import 'dart:math';

import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/domain/types/reminder_status.dart';

/// What a reminder means on a given day, and what «Виконано» does to it.
///
/// Every answer takes `now` from the caller rather than reading the clock, so
/// "a year from today" can be tested on any day of the year.
///
/// Days are compared as calendar days, never as durations. `DateTimeX`'s
/// `calendarDaysUntil` is not reused: it moves both dates into the phone's zone,
/// and a UTC midnight moved to New York is the evening before.
extension ReminderSchedule on Reminder {
  /// The calendar day the phone shows at [moment], in the shape [Reminder.dueOn]
  /// is kept in. What a date picker returns goes through this before it is
  /// stored.
  static DateTime dayOf(DateTime moment) {
    final local = moment.toLocal();

    return DateTime.utc(local.year, local.month, local.day);
  }

  /// Negative once the day has passed; zero on the day itself.
  int daysLeftOn(DateTime now) => dueOn.difference(dayOf(now)).inDays;

  ReminderStatus statusOn(DateTime now) {
    if (doneAt != null) return ReminderStatus.done;

    final daysLeft = daysLeftOn(now);
    if (daysLeft < 0) return ReminderStatus.overdue;
    if (daysLeft <= leadDays) return ReminderStatus.soon;

    return ReminderStatus.later;
  }

  /// The reminder as it stands after «Виконано» on [now].
  ///
  /// A one-off is closed. A repeating one moves forward by whole periods
  /// counted from its own date, not from today: an insurance policy renews on
  /// its anniversary however late it was paid. It moves until it lands after
  /// today, so a boiler service three years overdue comes back next year, not
  /// as two more overdue rows to tick off.
  ///
  /// A month that is too short takes its last day: 31 January plus a month is
  /// 28 February. The 31st is not remembered, so the month after is the 28th
  /// too — the stored date is all there is.
  Reminder completedOn(DateTime now) {
    final months = repeatMonths;
    if (months == null || months <= 0) return copyWith(doneAt: now.toUtc());

    final today = dayOf(now);
    int periods = 1;
    DateTime next = _plusMonths(dueOn, months);
    while (!next.isAfter(today)) {
      periods++;
      next = _plusMonths(dueOn, months * periods);
    }

    return copyWith(dueOn: next);
  }

  static DateTime _plusMonths(DateTime day, int months) {
    final monthIndex = day.month - 1 + months;
    final year = day.year + monthIndex ~/ 12;
    final month = monthIndex % 12 + 1;
    // Day zero of the next month is the last day of this one.
    final lastDay = DateTime.utc(year, month + 1, 0).day;

    return DateTime.utc(year, month, min(day.day, lastDay));
  }
}
