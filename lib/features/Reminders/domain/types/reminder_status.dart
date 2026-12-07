/// Where a reminder stands on a given day, in the order a list shows them.
enum ReminderStatus {
  /// The day has passed and nobody pressed «Виконано».
  overdue,

  /// Within the reminder's lead: the day itself counts.
  soon,

  /// Further away than the lead.
  later,

  /// A one-off that was done. A repeating reminder is never done.
  done,
}
