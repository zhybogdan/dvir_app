/// Where a reminder stands on a given day, in the order a list shows them.
enum ReminderStatus {
  /// The day has passed and nobody pressed «Виконано».
  overdue,

  /// Within the reminder's lead: the day itself counts.
  soon,

  /// Further away than the lead.
  later,

  /// Put aside by hand: keeps its date and is not due, however close or past
  /// that date is.
  paused,

  /// A one-off that was done. A repeating reminder is never done.
  done,
}
