import 'package:dvir/features/Home/application/writable_objects.dart';
import 'package:dvir/features/Shared/presentation/dv_select_field.dart';
import 'package:dvir/features/Units/domain/models/unit.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Asks which object something new belongs to, from a tab that lists every
/// object's — the phones and the papers.
///
/// Asks only where there is a choice: one object is the answer before the
/// question, and a sheet with one row in it is a tap for nothing.
abstract final class ObjectPicker {
  /// Null when there is nothing to choose from, or the sheet was dismissed.
  static Future<Unit?> choose(
    BuildContext context,
    List<WritableObject> objects,
  ) async => switch (objects) {
    [] => null,
    [final only] => only.unit,
    _ => await DvSelectField.choose<Unit?>(
      context,
      title: AppLocalizations.of(context).objectPickerTitle,
      value: null,
      options: [for (final object in objects) object.unit],
      labelOf: (unit) => unit?.label ?? '',
      // Headed by the house only where something stands inside one: a
      // heading over each lone object would repeat its name above it.
      groupOf: objects.any((object) => object.unit != object.root)
          ? (unit) =>
                objects.firstWhere((object) => object.unit == unit).root.label
          : null,
    ),
  };
}
