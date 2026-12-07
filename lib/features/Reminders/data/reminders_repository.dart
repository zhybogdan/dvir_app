import 'package:dvir/features/Reminders/domain/models/reminder.dart';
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

  /// [dueOn] is stored as the calendar day the phone shows for it.
  Future<void> addReminder({
    required ScopeRef scope,
    required String title,
    required DateTime dueOn,
    int leadDays = Reminder.defaultLeadDays,
    int? repeatMonths,
    String? documentId,
  });

  /// Saves an edited reminder, «Виконано» included — what that changes is
  /// decided by `ReminderSchedule.completedOn`, not here. The scope cannot be
  /// changed this way.
  Future<void> updateReminder(Reminder reminder);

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
