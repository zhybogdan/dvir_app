import 'package:dvir/app/theme.dart';
import 'package:dvir/core/extensions/build_context_x.dart';
import 'package:dvir/core/logging/tap_log.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// One place the island leads to.
///
/// [label] is never drawn. Four places each with a glyph people already know
/// read faster without words under them — but the word is what a screen reader
/// says and what a long press shows, so every tab carries one.
typedef DvNavItem = ({IconData icon, String label});

/// The app's four places, as a pill floating over the content.
///
/// Translucent with a blur under it, so the list scrolling beneath stays in
/// sight rather than ending at a slab nailed to the bottom edge. The page
/// underneath has to leave it room: [space] is what every scrolling screen in
/// the tabs adds to its bottom padding, which `AppShell` hands them through
/// `MediaQuery` rather than each screen knowing the island exists.
///
/// The chosen tab is a solid ink pill with the glyph cut out of it in the
/// page's colour (direction B, 2026-12-06). It replaced a pale primary wash,
/// which read as the quietest thing on the bar rather than the loudest. Ink and
/// page invert together, so in dark the pill is light and the glyph dark. No
/// word in the pill as the drawing had: a slot is a quarter of the bar, about
/// 90 points on a phone, and «Кому дзвонити» beside its glyph needs 130.
///
/// The pill is one shape that travels to the tab chosen, not four that blink
/// on and off: the movement says where you came from as well as where you
/// are. A pressed glyph sinks a little and springs back, so the tap is felt
/// before the page has changed.
class DvNavIsland extends StatelessWidget {
  const DvNavIsland({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final List<DvNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const double height = 56;

  /// The height the island takes above the system's own inset: itself, and
  /// the gap under it.
  static const double space = height + AppSpacing.md;

  /// Long enough to be seen travelling between two tabs, short enough that the
  /// next screen is never waiting on it.
  static const Duration _slide = Duration(milliseconds: 280);

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final radius = BorderRadius.circular(height / 2);
    // The system's "remove animations" switch is honoured here rather than
    // left to Flutter: a pill sliding across the bar is exactly the movement
    // that setting exists to stop.
    final motion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : _slide;

    return DecoratedBox(
      // The shadow outside the clip, or the clip cuts it off.
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppShadows.card(scheme.brightness),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: AppGlass.blur,
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: AppGlass.fill(scheme),
              borderRadius: radius,
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Material(
              color: Colors.transparent,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: _Pill(
                      index: selectedIndex,
                      count: items.length,
                      duration: motion,
                    ),
                  ),
                  // Equal slots rather than `spaceAround`: the same centres,
                  // and the pill can find a tab by its index alone.
                  Row(
                    children: [
                      for (final (index, item) in items.indexed)
                        Expanded(
                          child: _Tab(
                            item: item,
                            selected: index == selectedIndex,
                            animate: motion != Duration.zero,
                            onTap: () {
                              // Felt only when the place changes: a tap on the
                              // open tab is a way home, not a choice.
                              if (index != selectedIndex) {
                                HapticFeedback.selectionClick();
                              }
                              onSelected(index);
                            },
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The ink shape under the chosen tab, sliding to whichever is chosen next.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.index,
    required this.count,
    required this.duration,
  });

  final int index;
  final int count;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final count = this.count;
    // -1 is the first slot's centre, 1 the last's: a slot a [count]th of the
    // width wide sits flush at either edge.
    final x = count < 2 ? 0.0 : -1 + 2 * index / (count - 1);

    return AnimatedAlign(
      alignment: Alignment(x, 0),
      duration: duration,
      curve: Curves.easeOutCubic,
      child: FractionallySizedBox(
        widthFactor: 1 / count,
        child: Center(
          child: Container(
            width: _Tab.width,
            height: _Tab.height,
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: context.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatefulWidget {
  const _Tab({
    required this.item,
    required this.selected,
    required this.animate,
    required this.onTap,
  });

  final DvNavItem item;
  final bool selected;
  final bool animate;
  final VoidCallback onTap;

  /// The glyph and the room around it, which is also the pill's size.
  static const double width = 56;
  static const double height = 40;

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final selected = widget.selected;
    final animate = widget.animate;
    final onTap = widget.onTap;
    final scheme = context.colorScheme;
    final pressed = _pressed && animate;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: Tooltip(
        message: item.label,
        child: Center(
          child: InkResponse(
            onTap: loggedTap('tab: ${item.label}', onTap),
            onHighlightChanged: (value) => setState(() => _pressed = value),
            customBorder: const StadiumBorder(),
            child: AnimatedScale(
              scale: pressed ? 0.86 : 1,
              // In quickly, out with a little overshoot: the spring is what
              // makes it read as a press rather than as a flicker.
              duration: Duration(milliseconds: pressed ? 90 : 320),
              curve: pressed ? Curves.easeOut : Curves.easeOutBack,
              child: SizedBox(
                width: _Tab.width,
                height: _Tab.height,
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(
                    end: selected ? scheme.surface : scheme.onSurfaceVariant,
                  ),
                  duration: animate
                      ? const Duration(milliseconds: 200)
                      : Duration.zero,
                  builder: (context, color, child) =>
                      Icon(item.icon, size: 24, color: color),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
