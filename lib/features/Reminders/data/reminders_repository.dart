import 'package:dvir/features/Reminders/domain/models/object_reminder.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/domain/models/reminder_log_entry.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reminders_repository.g.dart';

/// Contract for the dates kept against a scope (Base).
///
/// Written against [ScopeRef] like contacts, although only the device has a
/// table for it so far: an OSBB's meter verification is the same kind of row.
abstract interface class RemindersRepository {
  /// One scope's reminders, done ones included, nearest date first.
  Future<List<Reminder>> remindersOf(ScopeRef scope);

  /// What is still ahead in every object, nested ones included, nearest date
  /// first: neither a closed one-off nor a paused one.
  Future<List<ObjectReminder>> openReminders();

  /// [dueOn] is stored as the calendar day the phone shows for it.
  Future<void> addReminder({
    required ScopeRef scope,
    required String title,
    required DateTime dueOn,
    int leadDays = Reminder.defaultLeadDays,
    int? repeatMonths,
    String? documentId,
  });

  /// Saves an edited reminder. Closing and pausing go through their own
  /// methods below, which keep the history, so [Reminder.doneAt] and
  /// [Reminder.pausedAt] are not written here. The scope cannot be changed
  /// this way.
  Future<void> updateReminder(Reminder reminder);

  /// «Виконано» on [now]: the history gains a line and the date moves as
  /// `ReminderSchedule.completedOn` says, both or neither. Returns the
  /// reminder as saved.
  Future<Reminder> completeReminder(String id, DateTime now);

  /// «Пропустити раз», like [completeReminder]. Repeating reminders only.
  Future<Reminder> skipReminder(String id, DateTime now);

  /// Takes back the latest line of the history — «Скасувати» after a press,
  /// «Повернути» on a closed one-off — and puts its date back. A line that is
  /// not the latest cannot be taken back: the date it would restore has been
  /// moved on since.
  Future<Reminder> undoLastLog(String reminderId);

  Future<Reminder> pauseReminder(String id, DateTime now);

  Future<Reminder> resumeReminder(String id, DateTime now);

  /// A reminder's history, latest first.
  Future<List<ReminderLogEntry>> logOf(String reminderId);

  /// A blank [note] clears it.
  Future<void> setLogNote(String logId, String? note);

  Future<void> deleteReminder(String id);
}

/// Defaults to throwing, and `main_unit.dart` overrides it.
///
/// The connected build has no `reminders` table in Postgres yet (see the
/// roadmap's deferred list), so there is no implementation to default to, and
/// a screen reaching for one should fail loudly rather than show an empty list.
@Riverpod(keepAlive: true)
RemindersRepository remindersRepository(Ref ref) =>
    throw UnsupportedError('This build has no reminders.');
