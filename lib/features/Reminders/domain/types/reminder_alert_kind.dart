/// Which of a reminder's two notifications this is.
enum ReminderAlertKind {
  /// The first day of its lead: time enough to book or to compare.
  soon,

  /// The day itself.
  due,
}
