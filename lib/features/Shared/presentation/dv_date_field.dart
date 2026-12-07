import 'package:dvir/app/icons.dart';
import 'package:dvir/app/theme.dart';
import 'package:dvir/core/extensions/build_context_x.dart';
import 'package:dvir/core/extensions/date_time_x.dart';
import 'package:material_ui/material_ui.dart';

/// Labelled field that reads as a text field and opens the calendar instead of
/// a keyboard.
///
/// A [FormField], unlike `DvSelectField`: a select always holds one of its
/// options, while a date can be missing, and "not picked yet" has to reach the
/// form's own `validate()` like any empty text box.
///
/// Hands back what the picker returns — the local midnight of the chosen day.
/// Turning that into whatever the caller stores is the caller's business.
class DvDateField extends FormField<DateTime> {
  DvDateField({
    required String label,
    required DateTime firstDate,
    required DateTime lastDate,
    super.key,
    super.initialValue,
    super.validator,
    String? hint,
    ValueChanged<DateTime>? onChanged,
  }) : super(
         autovalidateMode: AutovalidateMode.onUserInteraction,
         builder: (field) => _DateFieldBody(
           field: field,
           label: label,
           hint: hint,
           firstDate: firstDate,
           lastDate: lastDate,
           onChanged: onChanged,
         ),
       );
}

class _DateFieldBody extends StatelessWidget {
  const _DateFieldBody({
    required this.field,
    required this.label,
    required this.firstDate,
    required this.lastDate,
    this.hint,
    this.onChanged,
  });

  final FormFieldState<DateTime> field;
  final String label;
  final String? hint;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime>? onChanged;

  /// The picker refuses an initial date outside its range with an assertion,
  /// and a reminder edited after its day holds exactly such a date.
  DateTime _initialDate() {
    final value = field.value ?? DateTime.now();
    if (value.isBefore(firstDate)) return firstDate;
    if (value.isAfter(lastDate)) return lastDate;

    return value;
  }

  Future<void> _open(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _initialDate(),
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked == null) return;

    field.didChange(picked);
    onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final field = this.field;
    final value = field.value;
    final error = field.errorText;
    final scheme = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textTheme.labelLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        InkWell(
          onTap: () => _open(context),
          borderRadius: BorderRadius.circular(AppRadius.md),
          // The error is drawn by the decorator, as a text field draws it, so
          // the box turns red the same way. No blank helper line: it would
          // stretch the ripple below the visible box, as in `DvSelectField`.
          child: InputDecorator(
            isEmpty: value == null,
            decoration: InputDecoration(
              isDense: true,
              hintText: hint,
              errorText: error,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value?.asShortDate ?? '',
                    style: context.textTheme.bodyLarge,
                  ),
                ),
                Icon(AppIcons.date, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
