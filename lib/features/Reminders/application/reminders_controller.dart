import 'dart:async';

import 'package:dvir/core/riverpod/guarded_actions.dart';
import 'package:dvir/features/Reminders/data/reminders_repository.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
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

/// Adding, editing, completing, putting off and dropping the reminders of one
/// scope.
///
/// **A screen driving this must also listen to it**, as with
/// `ContactActions`: nothing watches it for a value, so without a listener it
/// is disposed the moment it is read, and its failures reach nobody.
@riverpod
class ReminderActions extends _$ReminderActions with GuardedActions {
  @override
  FutureOr<void> build(ScopeRef scope) {}

  Future<bool> add({
    required String title,
    required DateTime dueOn,
    int leadDays = Reminder.defaultLeadDays,
    int? repeatMonths,
    String? documentId,
  }) => _run(
    (repository) => repository.addReminder(
      scope: scope,
      title: title,
      dueOn: dueOn,
      leadDays: leadDays,
      repeatMonths: repeatMonths,
      documentId: documentId,
    ),
  );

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

  /// «Скасувати» from a toast and «Повернути» on a closed one-off.
  Future<Reminder?> undo(String reminderId) =>
      _save((repository) => repository.undoLastLog(reminderId));

  Future<bool> remove(String id) =>
      _run((repository) => repository.deleteReminder(id));

  // A toast outlives the screen that raised it, and with the screen goes the
  // listener keeping this notifier alive. «Скасувати» pressed after that is
  // dropped rather than thrown from a disposed ref: the date stays where it
  // was moved, which the list shows plainly.
  Future<bool> _run(Future<void> Function(RemindersRepository) call) async {
    if (!ref.mounted) return false;
    final repository = ref.read(remindersRepositoryProvider);

    return guardedVoid(
      () => call(repository),
      onSuccess: () => ref.invalidate(remindersProvider(scope)),
    );
  }

  Future<Reminder?> _save(
    Future<Reminder> Function(RemindersRepository) call,
  ) async {
    if (!ref.mounted) return null;
    final repository = ref.read(remindersRepositoryProvider);

    return guarded(
      () => call(repository),
      onSuccess: () => ref.invalidate(remindersProvider(scope)),
    );
  }

  Future<Reminder?> _move(Reminder moved) => _save((repository) async {
    await repository.updateReminder(moved);

    return moved;
  });
}
