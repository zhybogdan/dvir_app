import 'package:freezed_annotation/freezed_annotation.dart';

part 'reminder.freezed.dart';

/// A date an object has to be reminded of — insurance renewal, a boiler
/// service, the end of a warranty.
///
/// No `fromJson`, unlike the other models: reminders live only in the device's
/// database, so there is no row from Postgres to read one from yet. The scope id
/// is missing for the reason it is missing from `Contact`.
///
/// [dueOn] is a calendar day, not a moment: UTC midnight of that day, whatever
/// zone the phone is in. [doneAt] is set only on a one-off — a repeating
/// reminder moves [dueOn] forward instead (see `ReminderSchedule`). A paused
/// one ([pausedAt]) keeps its date and is not due until it is resumed.
///
/// [lastDoneAt] is not a column: it is the latest «Виконано» in the history,
/// read with the list so a row can say "Востаннє …" without a query of its
/// own. Writing a reminder back never writes it. [documentTitle] is read the
/// same way: the name of the paper [documentId] points at, for the row to show.
@freezed
abstract class Reminder with _$Reminder {
  const factory Reminder({
    required String id,
    required String title,
    required DateTime dueOn,
    @Default(Reminder.defaultLeadDays) int leadDays,
    int? repeatMonths,
    String? documentId,
    DateTime? doneAt,
    DateTime? pausedAt,
    DateTime? lastDoneAt,
    String? documentTitle,
  }) = _Reminder;

  /// A month ahead: enough to book a boiler service or compare insurance
  /// quotes. The column's default says the same.
  static const int defaultLeadDays = 30;
}
