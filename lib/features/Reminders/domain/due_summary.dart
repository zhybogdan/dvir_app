import 'package:dvir/features/Reminders/domain/models/object_reminder.dart';
import 'package:dvir/features/Reminders/domain/reminder_schedule.dart';
import 'package:dvir/features/Reminders/domain/types/reminder_status.dart';

/// What the line on «Мої об'єкти» says: how much is overdue, how much is
/// within its lead, and what those are.
///
/// Dates further away than their lead are not counted: the line is there only
/// while something wants doing, and «Скоро» lists the rest.
class DueSummary {
  const DueSummary({
    required this.overdue,
    required this.soon,
    required this.titles,
  });

  final int overdue;
  final int soon;

  /// Overdue ones first, nearest after — the order they are read in.
  final List<String> titles;

  /// Null when nothing is due: there is no line to draw.
  static DueSummary? of(List<ObjectReminder> reminders, DateTime now) {
    final due = [
      for (final one in reminders)
        if (one.reminder.statusOn(now) case final status
            when status == ReminderStatus.overdue ||
                status == ReminderStatus.soon)
          (status, one.reminder.title),
    ];
    if (due.isEmpty) return null;

    final overdue = due.where((one) => one.$1 == ReminderStatus.overdue).length;

    return DueSummary(
      overdue: overdue,
      soon: due.length - overdue,
      titles: [for (final (_, title) in due) title],
    );
  }
}
