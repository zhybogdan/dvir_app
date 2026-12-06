import 'package:dvir/app/theme.dart';
import 'package:dvir/core/extensions/build_context_x.dart';
import 'package:dvir/features/Units/application/unit_controller.dart';
import 'package:dvir/features/Units/domain/models/unit.dart';
import 'package:dvir/features/Units/presentation/unit_type_l10n.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The object's name, and where the place stands.
///
/// The name is printed on the page rather than left to the app bar: the bar
/// carries the controls that act on the object, and a screen that opens with
/// its own heading reads as a place you entered rather than as the row that
/// was tapped. Nothing else belongs here — every number that used to sit at
/// the top is printed beside the heading of the section it counts.
///
/// What the lines under the name say depends on what the object *is*:
///
/// - standing on its own, its kind and town on one line and the street on the
///   next. One line for all three wrapped wherever it ran out, which on a phone
///   was usually just before the house number: «22» alone under the street it
///   belongs to (owner, 2026-12-06);
/// - standing inside another, its kind and which object it is in. The address
///   below it belongs to the house around it, which is its parent's fact
///   rather than its own.
///
/// A name that is already the kind — a garage somebody called "Гараж" — drops
/// the kind and keeps only where it stands, because the line existed to say
/// something the name had not.
class UnitHead extends ConsumerWidget {
  const UnitHead({required this.unit, super.key});

  final Unit unit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = this.unit;
    final l10n = AppLocalizations.of(context);
    final text = context.textTheme;

    final parentId = unit.parentId;
    final type = unit.type.label(l10n);
    // Null while the object above is still being read, and for good after a
    // failure — in both cases the kind alone is true, where a half-written
    // "усередині:" would not be.
    final parent = parentId == null
        ? null
        : ref.watch(unitProvider(parentId)).value?.label;

    final muted = text.bodyMedium?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    // Only an object standing on its own has a street of its own.
    final address = parentId == null ? unit.address : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          unit.label,
          style: text.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.1,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(_line(l10n, type, parent), style: muted),
        if (address != null && address.trim().isNotEmpty)
          Text(_keepNumberWithStreet(address.trim()), style: muted),
      ],
    );
  }

  /// The address with the space before its last word made unbreakable when
  /// that word holds a digit, so a long street wraps with its number rather
  /// than leaving «22» on a line of its own. Only on screen: what was typed is
  /// stored as typed.
  String _keepNumberWithStreet(String address) {
    final cut = address.lastIndexOf(' ');
    if (cut <= 0) return address;

    final last = address.substring(cut + 1);
    if (!last.contains(RegExp(r'\d'))) return address;

    return '${address.substring(0, cut)}\u00A0$last';
  }

  String _line(AppLocalizations l10n, String type, String? parent) {
    if (parent != null) {
      return unit.label.toLowerCase() == type.toLowerCase()
          ? l10n.scopeNested(parent)
          : l10n.unitHeadInside(type, parent);
    }

    final city = unit.parentId == null ? unit.city?.trim() : null;

    return <String>[
      type,
      if (city != null && city.isNotEmpty) city,
    ].join(' · ');
  }
}
