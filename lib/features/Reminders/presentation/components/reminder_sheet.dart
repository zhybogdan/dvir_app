import 'package:dvir/app/theme.dart';
import 'package:dvir/core/extensions/build_context_x.dart';
import 'package:dvir/core/utils/field_lengths.dart';
import 'package:dvir/core/utils/validators.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/domain/reminder_schedule.dart';
import 'package:dvir/features/Reminders/presentation/reminder_l10n.dart';
import 'package:dvir/features/Shared/presentation/dv_button.dart';
import 'package:dvir/features/Shared/presentation/dv_date_field.dart';
import 'package:dvir/features/Shared/presentation/dv_segmented.dart';
import 'package:dvir/features/Shared/presentation/dv_select_field.dart';
import 'package:dvir/features/Shared/presentation/dv_sheet.dart';
import 'package:dvir/features/Shared/presentation/dv_text_field.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// What the sheet hands back. [dueOn] is already a calendar day as
/// [Reminder.dueOn] keeps it, and [repeatMonths] is null for a one-off.
typedef ReminderDraft = ({
  String title,
  DateTime dueOn,
  int? repeatMonths,
  int leadDays,
});

/// The four answers a reminder is made of, for writing one or changing it.
///
/// Hands the draft back instead of saving it, like `ContactSheet`: the list
/// that opened it owns the notifier and the reload.
class ReminderSheet extends StatefulWidget {
  const ReminderSheet({super.key, this.reminder, this.title});

  /// Null when writing a new reminder; the existing one when changing it.
  final Reminder? reminder;

  /// What a new reminder's title starts as — a document's name, when the
  /// date is set from it. Ignored when changing one.
  final String? title;

  /// How far ahead a date can be set: a passport or a long policy, not more.
  static const int yearsAhead = 30;

  /// Returns null when dismissed without saving.
  static Future<ReminderDraft?> open(
    BuildContext context, {
    Reminder? reminder,
    String? title,
  }) => showModalBottomSheet<ReminderDraft>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    routeSettings: const RouteSettings(name: 'ReminderSheet'),
    builder: (context) => ReminderSheet(reminder: reminder, title: title),
  );

  @override
  State<ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<ReminderSheet> {
  final _formKey = GlobalKey<FormState>();
  late final Reminder? _reminder = widget.reminder;

  late final _titleCtrl = TextEditingController(
    text: _reminder?.title ?? widget.title,
  );
  late DateTime? _dueOn = _reminder?.dueOn;
  late int _repeatMonths = _reminder?.repeatMonths ?? 0;
  late int _leadDays = _reminder?.leadDays ?? Reminder.defaultLeadDays;

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final form = _formKey.currentState;
    final dueOn = _dueOn;
    if (form == null || !form.validate() || dueOn == null) return;

    Navigator.of(context).pop((
      title: _titleCtrl.text.trim(),
      dueOn: dueOn,
      repeatMonths: _repeatMonths > 0 ? _repeatMonths : null,
      leadDays: _leadDays,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reminder = _reminder;
    final today = ReminderSchedule.dayOf(DateTime.now());
    final kept = reminder?.dueOn;
    // A past day is not offered for a new reminder. One edited after its day
    // keeps its own date reachable, or saving a new title would force a new
    // date too.
    final firstDate = kept != null && kept.isBefore(today) ? kept : today;
    final lastDate = DateTime.utc(today.year + ReminderSheet.yearsAhead);
    // A repeat written some other way still shows as itself, not as the
    // first option.
    final repeats = [
      ...reminderRepeatOptions,
      if (!reminderRepeatOptions.contains(_repeatMonths)) _repeatMonths,
    ];

    return DvSheet.form(
      title: reminder == null ? l10n.reminderAddTitle : l10n.reminderEditTitle,
      formKey: _formKey,
      children: [
        DvTextField(
          controller: _titleCtrl,
          label: l10n.reminderTitle,
          hint: l10n.reminderTitleHint,
          maxLength: FieldLength.reminderTitle,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.sentences,
          validator: (v) =>
              validateRequired(v, l10n.reminderTitleRequired) ??
              validateMaxLength(
                v,
                FieldLength.reminderTitle,
                l10n.fieldTooLong,
              ),
        ),
        DvDateField(
          label: l10n.reminderDate,
          hint: l10n.reminderDateHint,
          initialValue: _dueOn,
          firstDate: firstDate,
          lastDate: lastDate,
          validator: (value) =>
              value == null ? l10n.reminderDateRequired : null,
          // Only a picked date is converted: the kept one is a calendar day
          // already, and moving it through the phone's zone again would shift
          // it a day wherever the clock is behind UTC.
          onChanged: (picked) =>
              setState(() => _dueOn = ReminderSchedule.dayOf(picked)),
        ),
        DvSelectField<int>(
          label: l10n.reminderRepeat,
          value: _repeatMonths,
          options: repeats,
          labelOf: (months) => reminderRepeatLabel(months, l10n),
          onChanged: (months) => setState(() => _repeatMonths = months),
        ),
        _LeadPicker(
          value: _leadDays,
          onChanged: (days) => setState(() => _leadDays = days),
        ),
        DvButton(label: l10n.saveCta, onPressed: _submit),
      ],
    );
  }
}

/// A week to arrange a visit, a month to compare quotes, a quarter for what
/// needs a queue.
class _LeadPicker extends StatelessWidget {
  const _LeadPicker({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(
          l10n.reminderLead,
          style: context.textTheme.labelLarge?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        DvSegmented<int>(
          value: value,
          onChanged: onChanged,
          segments: [
            DvSegment(value: 7, label: l10n.reminderLeadWeek),
            DvSegment(
              value: Reminder.defaultLeadDays,
              label: l10n.reminderLeadMonth,
            ),
            DvSegment(value: 90, label: l10n.reminderLeadQuarter),
          ],
        ),
      ],
    );
  }
}
