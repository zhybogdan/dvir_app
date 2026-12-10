import 'package:dvir/app/theme.dart';
import 'package:dvir/core/extensions/build_context_x.dart';
import 'package:dvir/features/Shared/presentation/dv_divider.dart';
import 'package:material_ui/material_ui.dart';

/// The lines of one section held in one card, a hairline between each.
///
/// The other way to draw a list, beside [DvTile]'s card per row: for lines
/// that read as parts of one thing — the facts of an object, its dates, its
/// numbers. A frame round each would make five numbers look like five
/// settings; no frame at all left them the only section of an object lying
/// bare on the page.
class DvCardList extends StatelessWidget {
  const DvCardList({required this.children, super.key, this.footer});

  final List<Widget> children;

  /// The way on from the section — one more, or all of them — as the card's
  /// last line, so it belongs to the list rather than floating under it.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final children = this.children;
    final footer = this.footer;

    return DecoratedBox(
      decoration: AppSurfaces.card(context.colorScheme),
      // Transparent, as in DvTile: the fill is the decoration's. Clipped, so
      // the ink of a tapped line stops at the card's corners.
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, child) in children.indexed) ...[
              if (index > 0) const DvDivider(),
              child,
            ],
            if (footer != null) ...[
              if (children.isNotEmpty) const DvDivider(),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: footer,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
