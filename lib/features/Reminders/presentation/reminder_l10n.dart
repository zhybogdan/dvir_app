import 'package:dvir/l10n/app_localizations.dart';

/// The repeats the sheet offers, as month counts — the shape the column keeps.
///
/// Zero stands for "no repeat" here rather than null: a picker hands back null
/// for "dismissed", and "no repeat" chosen on purpose must not read as that.
/// Years beyond a few are the long cycles of a house — a meter's verification,
/// a roof inspection.
const List<int> reminderRepeatOptions = [0, 1, 3, 6, 12, 24, 36, 48, 60, 120];

/// How a repeat reads to a person: whole years as years, the rest as months.
String reminderRepeatLabel(int? months, AppLocalizations l10n) {
  if (months == null || months <= 0) return l10n.reminderRepeatNone;
  // Words of their own, not the plural's `=1`: gen-l10n lets the `one` branch
  // override it, and "Кожен 1 рік" is what would have shown.
  if (months == 1) return l10n.reminderRepeatMonthly;
  if (months == 12) return l10n.reminderRepeatYearly;
  if (months % 12 == 0) return l10n.reminderRepeatYears(months ~/ 12);

  return l10n.reminderRepeatMonths(months);
}
