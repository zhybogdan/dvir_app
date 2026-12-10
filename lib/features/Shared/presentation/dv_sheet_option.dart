import 'package:dvir/app/icons.dart';
import 'package:dvir/app/theme.dart';
import 'package:dvir/core/extensions/build_context_x.dart';
import 'package:dvir/features/Shared/presentation/dv_icon_badge.dart';
import 'package:material_ui/material_ui.dart';

/// One choice in a [DvSheet] of choices.
///
/// Two kinds of sheet use it. A sheet of doors — where a document comes from,
/// where a copy goes — leaves [selected] null, and each row ends in the arrow
/// of a place to go. A sheet of one-of-a-set — a role — sets it, and the
/// current choice carries a tick instead.
class DvSheetOption extends StatelessWidget {
  const DvSheetOption({
    required this.label,
    required this.onTap,
    super.key,
    this.hint,
    this.icon,
    this.selected,
  });

  final String label;

  /// When this choice is the right one, in the person's own terms.
  final String? hint;

  final IconData? icon;

  final bool? selected;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hint = this.hint;
    final icon = this.icon;
    final selected = this.selected;
    final scheme = context.colorScheme;
    final styles = context.textTheme;

    return ListTile(
      // The sheet's gutter, not the tile's own 16: in a sheet every row
      // starts under the heading.
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      leading: icon == null ? null : DvIconBadge(icon: icon),
      title: Text(label, style: styles.titleSmall),
      subtitle: hint == null
          ? null
          : Text(
              hint,
              style: styles.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
      trailing: switch (selected) {
        null => Icon(AppIcons.forward, color: scheme.onSurfaceVariant),
        true => Icon(AppIcons.selected, color: scheme.primary),
        false => null,
      },
      onTap: onTap,
    );
  }
}
