import 'dart:async';

import 'package:dvir/core/error/failures.dart';
import 'package:dvir/core/riverpod/guarded_actions.dart';
import 'package:dvir/features/Reminders/application/today_controller.dart';
import 'package:dvir/features/Reminders/data/reminder_notifications.dart';
import 'package:dvir/features/Reminders/data/reminders_repository.dart';
import 'package:dvir/features/Reminders/domain/due_summary.dart';
import 'package:dvir/features/Reminders/domain/models/object_reminder.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/domain/models/reminder_log_entry.dart';
import 'package:dvir/features/Reminders/domain/reminder_schedule.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reminders_controller.g.dart';

/// The dates one scope keeps, nearest first, done ones included.
///
/// Kept alive like the other lists of the hub, and for the same reason: a
/// section scrolled out of view loses its last listener. Every action below
/// invalidates it.
@Riverpod(keepAlive: true)
Future<List<Reminder>> reminders(Ref ref, ScopeRef scope) =>
    ref.watch(remindersRepositoryProvider).remindersOf(scope);

/// What is ahead in every object at once, for «Скоро» and the line on the
/// home screen.
///
/// Kept alive because the home screen will watch it the whole session. Every
/// [ReminderActions], whatever its scope, invalidates it along with its own
/// list.
@Riverpod(keepAlive: true)
Future<List<ObjectReminder>> openReminders(Ref ref) =>
    ref.watch(remindersRepositoryProvider).openReminders();

/// What the line on «Мої об'єкти» says, or null while there is nothing to
/// say.
///
/// Null too while the list loads or when it failed: the line is a nudge, not
/// the list itself, and «Скоро» is where a failure is shown. It is also how
/// the connected build, which has no reminders at all, draws no line.
@riverpod
DueSummary? dueSummary(Ref ref) => switch (ref.watch(openRemindersProvider)) {
  AsyncData(:final value) => DueSummary.of(value, ref.watch(todayProvider)),
  _ => null,
};

/// One reminder's history, latest first — read when its sheet opens and let
/// go when it closes.
@riverpod
Future<List<ReminderLogEntry>> reminderLog(Ref ref, String reminderId) =>
    ref.watch(remindersRepositoryProvider).logOf(reminderId);

/// Adding, editing, completing, putting off, pausing and dropping the
/// reminders of one scope.
///
/// **A screen driving this must also listen to it**, as with
/// `ContactActions`: nothing watches it for a value, so without a listener it
/// is disposed the moment it is read, and its failures reach nobody.
@riverpod
class ReminderActions extends _$ReminderActions with GuardedActions {
  @override
  FutureOr<void> build(ScopeRef scope) {}

  /// Once it is saved, asks whether notifications may be shown — here and not
  /// at start-up, because a date just written is the one moment the question
  /// makes sense. Asked on every add: once it is answered, Android answers by
  /// itself without a dialog.
  Future<bool> add({
    required String title,
    required DateTime dueOn,
    int leadDays = Reminder.defaultLeadDays,
    int? repeatMonths,
    String? documentId,
  }) async {
    if (!ref.mounted) return false;
    final notifications = ref.read(reminderNotificationsProvider);

    final added = await _run(
      (repository) => repository.addReminder(
        scope: scope,
        title: title,
        dueOn: dueOn,
        leadDays: leadDays,
        repeatMonths: repeatMonths,
        documentId: documentId,
      ),
    );
    // Not awaited: the sheet closes on the answer to the add, not to the
    // dialog.
    if (added) unawaited(_askToNotify(notifications));

    return added;
  }

  static Future<void> _askToNotify(ReminderNotifications notifications) async {
    try {
      await notifications.requestPermission();
    } on Failure {
      // Logged by the data source. The reminder is saved and shown either way.
    }
  }

  Future<bool> edit(Reminder reminder) =>
      _run((repository) => repository.updateReminder(reminder));

  /// «Виконано», returning the reminder as saved — or null when it failed —
  /// so the row can say where a repeating one went.
  ///
  /// The clock is read here, at the press, not when the list was loaded: a
  /// screen left open overnight must not close yesterday.
  Future<Reminder?> complete(Reminder reminder) {
    final now = DateTime.now();

    return _save((repository) => repository.completeReminder(reminder.id, now));
  }

  /// «Пропустити раз», answering like [complete].
  Future<Reminder?> skip(Reminder reminder) {
    final now = DateTime.now();

    return _save((repository) => repository.skipReminder(reminder.id, now));
  }

  /// «Відкласти» by a stretch of time, answering like [complete]. A move, not a
  /// close: it leaves no line in the history, and is undone by moving it back.
  Future<Reminder?> postpone(
    Reminder reminder, {
    int days = 0,
    int months = 0,
  }) => _move(reminder.postponedOn(DateTime.now(), days: days, months: months));

  /// «Відкласти» to a day picked in the calendar, which hands back the local
  /// midnight of it.
  Future<Reminder?> moveTo(Reminder reminder, DateTime day) =>
      _move(reminder.copyWith(dueOn: ReminderSchedule.dayOf(day)));

  Future<Reminder?> pause(Reminder reminder) {
    final now = DateTime.now();

    return _save((repository) => repository.pauseReminder(reminder.id, now));
  }

  /// Answers like [complete]: a repeating one may come back at a later date.
  Future<Reminder?> resume(Reminder reminder) {
    final now = DateTime.now();

    return _save((repository) => repository.resumeReminder(reminder.id, now));
  }

  /// «Скасувати» from a toast and «Повернути» on a closed one-off.
  Future<Reminder?> undo(String reminderId) =>
      _save((repository) => repository.undoLastLog(reminderId));

  /// A blank [note] clears it.
  Future<bool> setNote(
    ReminderLogEntry line,
    String reminderId,
    String? note,
  ) => _run(
    (repository) => repository.setLogNote(line.id, note),
    onSuccess: () => ref.invalidate(reminderLogProvider(reminderId)),
  );

  Future<bool> remove(String id) =>
      _run((repository) => repository.deleteReminder(id));

  // A toast outlives the screen that raised it, and with the screen goes the
  // listener keeping this notifier alive. «Скасувати» pressed after that is
  // dropped rather than thrown from a disposed ref: the date stays where it
  // was moved, which the list shows plainly.
  Future<bool> _run(
    Future<void> Function(RemindersRepository) call, {
    void Function()? onSuccess,
  }) async {
    if (!ref.mounted) return false;
    final repository = ref.read(remindersRepositoryProvider);

    return guardedVoid(() => call(repository), onSuccess: onSuccess ?? _reload);
  }

  Future<Reminder?> _save(
    Future<Reminder> Function(RemindersRepository) call,
  ) async {
    if (!ref.mounted) return null;
    final repository = ref.read(remindersRepositoryProvider);

    return guarded(() => call(repository), onSuccess: _reload);
  }

  void _reload() => ref
    ..invalidate(remindersProvider(scope))
    ..invalidate(openRemindersProvider);

  Future<Reminder?> _move(Reminder moved) => _save((repository) async {
    await repository.updateReminder(moved);

    return moved;
  });
}
