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
    if (pausedAt != null) return ReminderStatus.paused;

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

    return copyWith(dueOn: _periodAfter(dayOf(now), months));
  }

  /// The reminder as it stands after «Пропустити раз» on [now]: the date moves
  /// as it would for «Виконано», and only the history tells the two apart.
  ///
  /// A one-off has no next date to skip to, so asking is a mistake rather
  /// than a no-op.
  Reminder skippedOn(DateTime now) {
    final months = repeatMonths;
    if (months == null || months <= 0) {
      throw StateError('A one-off reminder cannot be skipped.');
    }

    return copyWith(dueOn: _periodAfter(dayOf(now), months));
  }

  /// The reminder as it stands after «Відкласти» on [now].
  ///
  /// Counted from the later of its own date and today: an overdue boiler
  /// service put off a week is due a week from now, not still five days ago,
  /// and a date already ahead only moves further away.
  Reminder postponedOn(DateTime now, {int days = 0, int months = 0}) {
    final today = dayOf(now);
    final from = dueOn.isBefore(today) ? today : dueOn;
    final moved = _plusMonths(from, months);

    return copyWith(
      dueOn: DateTime.utc(moved.year, moved.month, moved.day + days),
    );
  }

  Reminder pausedOn(DateTime now) => copyWith(pausedAt: now.toUtc());

  /// The reminder as it stands when resumed on [now].
  ///
  /// A repeating one whose date went by during the pause comes back at its
  /// next date — today, if that is one — rather than overdue for a period
  /// nobody was asked about. A one-off keeps its date, overdue or not: a
  /// meter verification that was due is still due.
  Reminder resumedOn(DateTime now) {
    final months = repeatMonths;
    final today = dayOf(now);
    if (months == null || months <= 0 || !dueOn.isBefore(today)) {
      return copyWith(pausedAt: null);
    }

    final yesterday = DateTime.utc(today.year, today.month, today.day - 1);

    return copyWith(pausedAt: null, dueOn: _periodAfter(yesterday, months));
  }

  /// The first of [dueOn] plus whole periods that lands after [day].
  DateTime _periodAfter(DateTime day, int months) {
    int periods = 1;
    DateTime next = _plusMonths(dueOn, months);
    while (!next.isAfter(day)) {
      periods++;
      next = _plusMonths(dueOn, months * periods);
    }

    return next;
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
