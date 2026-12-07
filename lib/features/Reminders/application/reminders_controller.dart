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

/// Adding, editing, completing and dropping the reminders of one scope.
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
    final repository = ref.read(remindersRepositoryProvider);
    final completed = reminder.completedOn(DateTime.now());

    return guarded(() async {
      await repository.updateReminder(completed);

      return completed;
    }, onSuccess: () => ref.invalidate(remindersProvider(scope)));
  }

  Future<bool> remove(String id) =>
      _run((repository) => repository.deleteReminder(id));

  Future<bool> _run(Future<void> Function(RemindersRepository) call) {
    final repository = ref.read(remindersRepositoryProvider);

    return guardedVoid(
      () => call(repository),
      onSuccess: () => ref.invalidate(remindersProvider(scope)),
    );
  }
}
