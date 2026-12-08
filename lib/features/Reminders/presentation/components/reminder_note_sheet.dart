import 'package:dvir/core/utils/field_lengths.dart';
import 'package:dvir/core/utils/validators.dart';
import 'package:dvir/features/Shared/presentation/dv_button.dart';
import 'package:dvir/features/Shared/presentation/dv_sheet.dart';
import 'package:dvir/features/Shared/presentation/dv_text_field.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// A few words against one line of a reminder's history — who came, what was
/// replaced, what it cost.
///
/// Hands the text back instead of saving it, like `DocumentTitleSheet`.
class ReminderNoteSheet extends StatefulWidget {
  const ReminderNoteSheet({super.key, this.note});

  final String? note;

  /// Returns null when dismissed, and an empty string when the note was
  /// cleared and saved — the two are not the same answer.
  static Future<String?> open(BuildContext context, {String? note}) =>
      showModalBottomSheet<String>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        routeSettings: const RouteSettings(name: 'ReminderNoteSheet'),
        builder: (context) => ReminderNoteSheet(note: note),
      );

  @override
  State<ReminderNoteSheet> createState() => _ReminderNoteSheetState();
}

class _ReminderNoteSheetState extends State<ReminderNoteSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _noteCtrl = TextEditingController(text: widget.note);

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    Navigator.of(context).pop(_noteCtrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DvSheet.form(
      title: l10n.reminderNoteTitle,
      formKey: _formKey,
      children: [
        DvTextField(
          controller: _noteCtrl,
          hint: l10n.reminderNoteHint,
          maxLength: FieldLength.reminderNote,
          maxLines: 4,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.sentences,
          onSubmitted: (_) => _submit(),
          validator: (v) =>
              validateMaxLength(v, FieldLength.reminderNote, l10n.fieldTooLong),
        ),
        DvButton(label: l10n.saveCta, onPressed: _submit),
      ],
    );
  }
}
