import 'package:dvir/app/theme.dart';
import 'package:dvir/core/extensions/build_context_x.dart';
import 'package:material_ui/material_ui.dart';

/// An icon on a tinted rounded square, for the leading slot of a [DvTile].
///
/// A bare glyph beside a title reads as decoration; the same glyph on a filled
/// square reads as what the row *is*. Shared rather than private to the home
/// screen because the objects nested inside another are the same kind of row,
/// one level down.
class DvIconBadge extends StatelessWidget {
  const DvIconBadge({
    required this.icon,
    super.key,
    this.muted = false,
    this.dense = false,
    this.size,
    this.alarm,
  });

  final IconData icon;

  /// For a row that cannot be opened yet — a scope still waiting for approval,
  /// which reads as a request rather than as a place this person already lives
  /// in.
  final bool muted;

  /// Matches `DvTile.dense`: a list inside a screen, where the full-size badge
  /// stands taller than the two lines beside it.
  final bool dense;

  /// A size of its own, where neither of the two fits — the mark inside a
  /// type chip, which has a pill around it rather than a row.
  final double? size;

  /// A fill of its own and the glyph's colour on it, for the one row that is
  /// an alarm rather than a thing — the exception to the single fill below.
  final ({Color fill, Color glyph})? alarm;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final brightness = Theme.of(context).brightness;
    final box = size ?? (dense ? 36.0 : 44.0);
    // The ratio the two sizes above were drawn at, kept as one rule so a
    // third size cannot be given a glyph that reads heavier than theirs. Even
    // by construction: 44 → 24, 36 → 20, 28 → 16.
    final glyph = (box * 0.56 / 2).round() * 2.0;

    // One fill for every kind of row: seven colours read as a garland, and the
    // glyph already says what the thing is. A muted row keeps the grey wash —
    // colour there would say the row is live.
    final alarm = this.alarm;
    final fill = muted ? null : alarm?.fill ?? AppTones.mark.of(brightness);
    final color = scheme.onSurfaceVariant;

    return Container(
      width: box,
      height: box,
      decoration: BoxDecoration(
        color: fill ?? color.withValues(alpha: 0.12),
        // A 12 corner on a 28 square is most of the way to a circle, so the
        // smaller mark takes the smaller step and keeps the same shape.
        borderRadius: BorderRadius.circular(
          box < 36 ? AppRadius.sm : AppRadius.md,
        ),
      ),
      child: Icon(
        icon,
        color: fill == null ? color : alarm?.glyph ?? AppTones.on(brightness),
        size: glyph,
      ),
    );
  }
}
