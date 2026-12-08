/// What closed a date in a reminder's history.
///
/// Stored by [name], so renaming a value is a data migration.
enum ReminderLogKind {
  /// «Виконано».
  done,

  /// «Пропустити раз»: the date passed on purpose, nothing was done. Only a
  /// repeating reminder has one to skip.
  skipped,
}
