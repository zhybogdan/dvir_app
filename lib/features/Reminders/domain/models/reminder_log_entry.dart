import 'package:dvir/features/Reminders/domain/types/reminder_log_kind.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'reminder_log_entry.freezed.dart';

/// One line of a reminder's history: which date was closed, how, and when.
///
/// [dueOn] is the date as it stood before the press — a calendar day, kept
/// like `Reminder.dueOn` — and [at] is the moment of the press.
@freezed
abstract class ReminderLogEntry with _$ReminderLogEntry {
  const factory ReminderLogEntry({
    required String id,
    required ReminderLogKind kind,
    required DateTime dueOn,
    required DateTime at,
    String? note,
  }) = _ReminderLogEntry;
}
