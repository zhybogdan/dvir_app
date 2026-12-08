import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/domain/reminder_schedule.dart';
import 'package:dvir/features/Reminders/domain/types/reminder_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Reminder dueOn(
    int year,
    int month,
    int day, {
    int leadDays = 30,
    int? repeatMonths,
  }) => Reminder(
    id: 'r',
    title: 'Страховка',
    dueOn: DateTime.utc(year, month, day),
    leadDays: leadDays,
    repeatMonths: repeatMonths,
  );

  // Noon, so the phone's zone cannot move the day in either direction.
  DateTime on(int year, int month, int day) => DateTime(year, month, day, 12);

  group('dayOf', () {
    test('keeps the day the phone shows, as UTC midnight', () {
      expect(
        ReminderSchedule.dayOf(DateTime(2026, 12, 7, 23, 59)),
        DateTime.utc(2026, 12, 7),
      );
    });

    test('a moment already in UTC is read as the phone would show it', () {
      final moment = DateTime.utc(2026, 12, 7, 12);
      final local = moment.toLocal();

      expect(
        ReminderSchedule.dayOf(moment),
        DateTime.utc(local.year, local.month, local.day),
      );
    });
  });

  group('statusOn', () {
    test('the day itself is soon, not overdue', () {
      expect(dueOn(2026, 12, 7).statusOn(on(2026, 12, 7)), ReminderStatus.soon);
    });

    test('the day after is overdue', () {
      expect(
        dueOn(2026, 12, 7).statusOn(on(2026, 12, 8)),
        ReminderStatus.overdue,
      );
    });

    test('the lead counts its last day in', () {
      final reminder = dueOn(2026, 12, 31, leadDays: 7);

      expect(reminder.statusOn(on(2026, 12, 24)), ReminderStatus.soon);
      expect(reminder.statusOn(on(2026, 12, 23)), ReminderStatus.later);
    });

    test('done wins over an expired date', () {
      final reminder = dueOn(
        2026,
        1,
        1,
      ).copyWith(doneAt: DateTime.utc(2026, 1, 2));

      expect(reminder.statusOn(on(2026, 12, 7)), ReminderStatus.done);
    });

    test('days left are calendar days across a change of the clocks', () {
      // Ukraine moves the clocks forward on the last Sunday of March.
      expect(dueOn(2027, 4, 1).daysLeftOn(on(2027, 3, 20)), 12);
    });
  });

  group('completedOn', () {
    test('a one-off is closed and keeps its date', () {
      final done = dueOn(2026, 12, 7).completedOn(on(2026, 12, 7));

      expect(done.doneAt, isNotNull);
      expect(done.dueOn, DateTime.utc(2026, 12, 7));
    });

    test('a yearly one paid early moves a year from its own date', () {
      final next = dueOn(
        2026,
        12,
        20,
        repeatMonths: 12,
      ).completedOn(on(2026, 12, 7));

      expect(next.dueOn, DateTime.utc(2027, 12, 20));
      expect(next.doneAt, isNull);
    });

    test('done late still renews on the anniversary, not from today', () {
      final next = dueOn(
        2026,
        11,
        1,
        repeatMonths: 12,
      ).completedOn(on(2026, 12, 7));

      expect(next.dueOn, DateTime.utc(2027, 11, 1));
    });

    test('long overdue lands on the first date after today', () {
      final next = dueOn(
        2024,
        3,
        15,
        repeatMonths: 12,
      ).completedOn(on(2026, 12, 7));

      expect(next.dueOn, DateTime.utc(2027, 3, 15));
    });

    test('done on its day moves on rather than staying due today', () {
      final next = dueOn(
        2026,
        12,
        7,
        repeatMonths: 6,
      ).completedOn(on(2026, 12, 7));

      expect(next.dueOn, DateTime.utc(2027, 6, 7));
    });

    test('a month too short takes its last day', () {
      final next = dueOn(
        2027,
        1,
        31,
        repeatMonths: 1,
      ).completedOn(on(2027, 1, 31));

      expect(next.dueOn, DateTime.utc(2027, 2, 28));
    });

    test('29 February every year falls on the 28th', () {
      final next = dueOn(
        2028,
        2,
        29,
        repeatMonths: 12,
      ).completedOn(on(2028, 2, 29));

      expect(next.dueOn, DateTime.utc(2029, 2, 28));
    });

    test('every two years crosses the year boundary', () {
      final next = dueOn(
        2026,
        11,
        30,
        repeatMonths: 24,
      ).completedOn(on(2026, 11, 30));

      expect(next.dueOn, DateTime.utc(2028, 11, 30));
    });

    // A zero would loop forever; nothing writes one, but a bad copy could.
    test('a repeat of zero months is treated as a one-off', () {
      final done = dueOn(
        2026,
        12,
        7,
        repeatMonths: 0,
      ).completedOn(on(2026, 12, 7));

      expect(done.doneAt, isNotNull);
    });
  });

  group('skippedOn', () {
    test('moves a repeating one as «Виконано» would', () {
      final reminder = dueOn(2026, 3, 15, repeatMonths: 12);

      expect(
        reminder.skippedOn(on(2026, 3, 10)).dueOn,
        reminder.completedOn(on(2026, 3, 10)).dueOn,
      );
      expect(reminder.skippedOn(on(2026, 3, 10)).doneAt, isNull);
    });

    test('a one-off has nothing to skip to', () {
      expect(
        () => dueOn(2026, 3, 15).skippedOn(on(2026, 3, 10)),
        throwsStateError,
      );
    });
  });

  group('resumedOn', () {
    test('a repeating one that went by comes back at its next date', () {
      final resumed = dueOn(
        2025,
        3,
        15,
        repeatMonths: 12,
      ).pausedOn(on(2025, 3, 1)).resumedOn(on(2026, 6, 1));

      expect(resumed.dueOn, DateTime.utc(2027, 3, 15));
      expect(resumed.pausedAt, isNull);
    });

    test('a repeating one resumed on its own day stays due today', () {
      final resumed = dueOn(
        2025,
        3,
        15,
        repeatMonths: 12,
      ).pausedOn(on(2025, 3, 1)).resumedOn(on(2026, 3, 15));

      expect(resumed.dueOn, DateTime.utc(2026, 3, 15));
    });

    test('a repeating one still ahead keeps its date', () {
      final resumed = dueOn(
        2026,
        9,
        1,
        repeatMonths: 12,
      ).pausedOn(on(2026, 3, 1)).resumedOn(on(2026, 6, 1));

      expect(resumed.dueOn, DateTime.utc(2026, 9, 1));
    });

    test('a one-off keeps its date, overdue or not', () {
      final resumed = dueOn(
        2025,
        3,
        15,
      ).pausedOn(on(2025, 3, 1)).resumedOn(on(2026, 6, 1));

      expect(resumed.dueOn, DateTime.utc(2025, 3, 15));
      expect(resumed.statusOn(on(2026, 6, 1)), ReminderStatus.overdue);
    });
  });

  group('postponedOn', () {
    test('a date ahead moves on from itself', () {
      final moved = dueOn(2026, 9, 1).postponedOn(on(2026, 6, 1), days: 7);

      expect(moved.dueOn, DateTime.utc(2026, 9, 8));
    });

    test('an overdue date moves on from today', () {
      final moved = dueOn(2026, 5, 20).postponedOn(on(2026, 6, 1), days: 7);

      expect(moved.dueOn, DateTime.utc(2026, 6, 8));
    });

    test('a month from the 31st takes the last day of the next', () {
      final moved = dueOn(2027, 1, 31).postponedOn(on(2027, 1, 10), months: 1);

      expect(moved.dueOn, DateTime.utc(2027, 2, 28));
    });

    test('a week crosses the end of the year', () {
      final moved = dueOn(2026, 12, 28).postponedOn(on(2026, 12, 1), days: 7);

      expect(moved.dueOn, DateTime.utc(2027, 1, 4));
    });
  });

  group('statusOn, paused', () {
    test('a paused one is not due, even overdue', () {
      final paused = dueOn(2026, 3, 15).pausedOn(on(2026, 3, 1));

      expect(paused.statusOn(on(2026, 6, 1)), ReminderStatus.paused);
    });

    test('done is said before paused', () {
      final both = dueOn(
        2026,
        3,
        15,
      ).pausedOn(on(2026, 3, 1)).completedOn(on(2026, 3, 2));

      expect(both.statusOn(on(2026, 6, 1)), ReminderStatus.done);
    });
  });
}
