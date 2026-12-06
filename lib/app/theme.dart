import 'dart:ui';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;

import 'package:material_ui/material_ui.dart';

/// App-wide Material 3 theme derived from a single seed color.
///
/// Component defaults (inputs, buttons) are set here so shared `Dv*` widgets
/// stay thin and every screen inherits the same look without re-styling.
class AppTheme {
  const AppTheme._();

  static const Color _seed = AppColors.brand;

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  /// The app's typeface, named once because two places need it by name: the
  /// theme itself, and the button style that does not inherit from it.
  static const String fontFamily = 'Inter';

  static ThemeData _build(Brightness brightness) {
    final scheme = _krayda(
      ColorScheme.fromSeed(seedColor: _seed, brightness: brightness),
    );

    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: fontFamily,
    );

    return base.copyWith(
      // A screen slides in from the side on Android too, the way iOS does it.
      // Android's own fade-and-grow says only that something changed; a
      // slide says which way — deeper into the house or back out of it —
      // and the page left behind darkens under the new one rather than
      // vanishing. The price is Android's predictive back preview, which
      // only its own transition draws.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      scaffoldBackgroundColor: scheme.surface,
      textTheme: _headings(base.textTheme),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
      ),
      // The page lifted up, and not Material's `surfaceContainerLow`, which
      // here is the white a card and a field are filled with: on a white
      // sheet the fields inside it are told from their ground by their
      // border alone. The 28 corner is M3's own and is what was drawn.
      bottomSheetTheme: BottomSheetThemeData(
        modalBackgroundColor: scheme.surface,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        hintStyle: TextStyle(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.5),
        ),
        // `outline` and not the quiet fill a field used to be bordered with:
        // the field is filled with the same white a card is, so a border of
        // that fill reads 1.21:1 and the field stops looking like a field.
        border: _fieldBorder(BorderSide(color: scheme.outline)),
        enabledBorder: _fieldBorder(BorderSide(color: scheme.outline)),
        focusedBorder: _fieldBorder(
          BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: _fieldBorder(BorderSide(color: scheme.error)),
        focusedErrorBorder: _fieldBorder(
          BorderSide(color: scheme.error, width: 2),
        ),
        errorStyle: TextStyle(
          color: scheme.error,
          fontSize: 12,
          height: 1.3,
          fontWeight: FontWeight.w500,
        ),
        helperStyle: const TextStyle(fontSize: 12, height: 1.3),
        errorMaxLines: 1,
        helperMaxLines: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          // The family is spelled out although the theme already carries it.
          // A button's label is not merged with the text theme the way a
          // field's label is: `ButtonStyle.textStyle` is handed to the label
          // as it stands, so a null family here is the platform's font — and
          // the one string in the app not drawn in Inter.
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: scheme.primary),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size.fromHeight(48)),
          // Material fills the chosen segment with `secondaryContainer` — a
          // tone at low alpha over a surface, which is the thing this palette
          // was rebuilt to stop doing. In dark it arrives a muddy grey-violet
          // and the chosen option ends up quieter than the ones beside it.
          // Solid, the way every other mark in the app is.
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.primary
                : Colors.transparent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurface,
          ),
          // `outline` and not `outlineVariant`, for the reason the input
          // field's border carries: a hairline meant for a card's edge reads
          // about 1.1:1 against the page this control stands on.
          side: WidgetStatePropertyAll(BorderSide(color: scheme.outline)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
          // Spelled out for the same reason the filled button spells it out:
          // `ButtonStyle.textStyle` is handed to the label as written.
          textStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontFamily: fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  /// The generated scheme with its accent and its surfaces replaced.
  ///
  /// Every surface M3 derives is a tint of the seed, which is how the app once
  /// ended up with a tinted page and an accent that had nowhere to sound. The
  /// values are measured rather than picked — `theme_contrast_test.dart` holds
  /// every pair of them to its floor — and the text roles move together with
  /// the grounds they sit on, so no reading gets worse.
  ///
  /// `primary` is pinned rather than left generated, which it was while the
  /// accent happened to be what the seed derived. It no longer is: the accent
  /// is a chosen value, and a seed that lands near it by luck is not a
  /// decision. What stays generated is the error family and the roles nothing
  /// reads.
  ///
  /// A card is 1.11:1 against the page here and 1.09:1 in dark. That is not a
  /// value to improve — no pair of light surfaces reaches 3:1 — so the card is
  /// separated by its shadow (its hairline, in dark) and the gap, and never by
  /// its tint.
  static ColorScheme _krayda(ColorScheme base) => switch (base.brightness) {
    Brightness.light => base.copyWith(
      primary: const Color(0xFF3730A3),
      onPrimary: const Color(0xFFFFFFFF),
      surface: const Color(0xFFF1F3F7),
      onSurface: const Color(0xFF13161C),
      onSurfaceVariant: const Color(0xFF5B6170),
      surfaceContainerLow: const Color(0xFFFFFFFF),
      surfaceContainerHigh: const Color(0xFFFFFFFF),
      surfaceContainerHighest: const Color(0xFFE4E7EF),
      outline: const Color(0xFF7A8295),
      outlineVariant: const Color(0xFFDDE0E8),
    ),
    // The accent inverts in dark, as `onPrimary` does with it: a label drawn
    // white on this periwinkle would read 1.8:1.
    Brightness.dark => base.copyWith(
      primary: const Color(0xFFB9BDFF),
      onPrimary: const Color(0xFF222063),
      surface: const Color(0xFF0F1115),
      onSurface: const Color(0xFFE5E7EE),
      onSurfaceVariant: const Color(0xFF9AA0B0),
      surfaceContainerLow: const Color(0xFF171A21),
      surfaceContainerHigh: const Color(0xFF1D2029),
      surfaceContainerHighest: const Color(0xFF232733),
      outline: const Color(0xFF7B8294),
      outlineVariant: const Color(0xFF2A2E3A),
    ),
  };

  /// Heavier weights for titles and headlines; body and label keep the M3
  /// defaults (Regular / Medium) so running text stays comfortable to read.
  static TextTheme _headings(TextTheme base) => base.copyWith(
    displayLarge: base.displayLarge?.copyWith(fontWeight: FontWeight.w700),
    displayMedium: base.displayMedium?.copyWith(fontWeight: FontWeight.w700),
    displaySmall: base.displaySmall?.copyWith(fontWeight: FontWeight.w600),
    headlineLarge: base.headlineLarge?.copyWith(fontWeight: FontWeight.w700),
    headlineMedium: base.headlineMedium?.copyWith(fontWeight: FontWeight.w600),
    headlineSmall: base.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
    titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w600),
    titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
  );

  static OutlineInputBorder _fieldBorder(BorderSide side) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.md),
    borderSide: side,
  );
}

/// Spacing scale (multiples of 4) — use instead of raw `EdgeInsets` numbers.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// The padding a scrolling page gives its content.
///
/// The gutter on three sides, and on the fourth the gutter *plus* whatever the
/// screen keeps for itself at the bottom: the system's gesture bar, and inside
/// the tabs the island floating over the content. A list padded with a bare
/// `EdgeInsets.all` ends its last row under the island, where it can be seen
/// through the blur and not tapped.
extension PagePadding on BuildContext {
  EdgeInsets get pagePadding => EdgeInsets.fromLTRB(
    AppSpacing.lg,
    AppSpacing.lg,
    AppSpacing.lg,
    AppSpacing.lg + MediaQuery.paddingOf(this).bottom,
  );
}

/// Bounds on the system text size the app will follow.
///
/// A ceiling rather than a fixed 1.0: someone who set a larger font did it
/// because they need it, and pinning the scale takes that away. The cap is what
/// the layouts were checked against — see `test/app/text_scale_test.dart`.
abstract final class AppTextScale {
  static const double max = 1.4;
}

/// Corner-radius scale for cards, fields and buttons.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 20;

  /// A card's corner — larger than [lg], which stays where it is because the
  /// splash tile has to match the square Android drew before Flutter started.
  static const double xl = 28;
}

/// Frosted glass: the page's own colour, let partly through, over a blur of
/// whatever scrolls beneath it.
///
/// One recipe for the two surfaces that float over content — the tab island
/// at the bottom and the app bar at the top — so the two read as the same
/// material rather than as two guesses at it.
abstract final class AppGlass {
  static final ImageFilter blur = ImageFilter.blur(sigmaX: 20, sigmaY: 20);

  /// A touch more opaque in dark: the same alpha over a dark page lets the
  /// cards beneath show through as grey smears.
  static Color fill(ColorScheme scheme) => scheme.surface.withValues(
    alpha: scheme.brightness == Brightness.dark ? 0.72 : 0.78,
  );

  /// Denser for the app bar: what passes under it is the page's own heading,
  /// type four times the size of a card's, and at the island's alpha it came
  /// through as a grey band. A hairline under it, as on iOS, makes the edge
  /// the blur stops at read as a decision rather than a seam.
  static Color barFill(ColorScheme scheme) => scheme.surface.withValues(
    alpha: scheme.brightness == Brightness.dark ? 0.86 : 0.9,
  );
}

/// The shadows the app draws for itself, where Material's own elevation gives
/// one flat blur and the palette asks for something softer.
abstract final class AppShadows {
  /// The lift under a card: a wide, faint shadow that lets the card float, and
  /// a close one that keeps its lower edge from dissolving into the page. The
  /// tint is the palette's ink at 8% and 4%, not `scheme.shadow`, which is pure
  /// black and goes muddy over a cold page.
  ///
  /// Empty in dark. A shadow over a near-black page shows nothing, and there
  /// the card's hairline does the separating instead.
  static List<BoxShadow> card(Brightness brightness) =>
      brightness == Brightness.dark ? const [] : _card;

  static const List<BoxShadow> _card = [
    BoxShadow(color: Color(0x1413161C), blurRadius: 32, offset: Offset(0, 12)),
    BoxShadow(color: Color(0x0A13161C), blurRadius: 6, offset: Offset(0, 2)),
  ];
}

/// What tells a block from the page: the fill and the lift in light, the fill
/// and the hairline in dark.
///
/// Never the fill alone. A card is 1.11:1 against the page and no better grey
/// exists — that measurement is in `test/app/theme_contrast_test.dart` — so a
/// block given the fill and nothing else is a white hole in a grey page rather
/// than a card. In light the wide shadow carries the edge, and the grey
/// hairline that used to is gone: under a soft lift it read as a drawn frame
/// (direction B, 2026-12-06). The border stays, in the card's own white, so
/// the card is the same size in both themes. The app draws these blocks in
/// several places (a tile, an empty state, the invite code, the object's
/// specs); they are one shape, and this is where that shape is decided.
abstract final class AppSurfaces {
  static BoxDecoration card(ColorScheme scheme) => BoxDecoration(
    color: scheme.surfaceContainerLow,
    borderRadius: BorderRadius.circular(AppRadius.xl),
    border: Border.all(
      color: scheme.brightness == Brightness.dark
          ? scheme.outlineVariant
          : scheme.surfaceContainerLow,
    ),
    boxShadow: AppShadows.card(scheme.brightness),
  );

  /// The page the cards lie on, in light: the surface at the top, where the
  /// app bar of the same colour sits on it, cooling to a faint lilac at the
  /// bottom. The tint is too slight to read as a colour; it is there so the
  /// page has depth rather than being one flat grey (direction B, 2026-12-06).
  ///
  /// Measured at the lilac end: muted text 4.91:1, `outline` 3.05:1, the
  /// primary 7.88:1 — every pair the page carries still clears its bar.
  ///
  /// Null in dark, where a gradient between two near-blacks is a band nobody
  /// sees and the card's hairline already does the separating.
  static BoxDecoration? ground(ColorScheme scheme) =>
      scheme.brightness == Brightness.dark
      ? null
      : BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [scheme.surface, _groundMiddle, _groundEnd],
          ),
        );

  static const Color _groundMiddle = Color(0xFFECEBF3);
  static const Color _groundEnd = Color(0xFFE8E3EE);
}

/// A colour in both themes.
///
/// Two values and not one, for the reason `primary` has two: a fill that reads
/// at 9.9:1 on a white card is 1.75:1 on a dark one, and the badge stops being
/// a badge. The glyph drawn on it reads [AppTones.on], which inverts with it.
@immutable
class Tone {
  const Tone({required this.light, required this.dark});

  final Color light;
  final Color dark;

  Color of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}

/// The one fill every mark is drawn on — the badge of a row, a contact's
/// initial.
///
/// One rather than a colour per kind of thing. Seven were tried from
/// 2026-11-13 and read as a garland; the wash before them read as one grey
/// sheet. A solid brand fill sits between the two, and the glyph is what says
/// a house from a garage, a scan from a photo.
///
/// Measured: white on the light fill clears 9:1, the fill clears 9:1 against a
/// white card, and in dark it clears 8:1 against the card with near-black on
/// it.
abstract final class AppTones {
  static const Tone mark = Tone(
    light: Color(0xFF3730A3),
    dark: Color(0xFFB9BDFF),
  );

  /// What is drawn **on** a tone — never a literal white, which in dark would
  /// read 1.3:1 on this fill.
  static Color on(Brightness brightness) => brightness == Brightness.dark
      ? const Color(0xFF0F1115)
      : const Color(0xFFFFFFFF);
}

/// Fixed brand colours that are not derived from the scheme and stay constant
/// across light and dark — e.g. the mark inside an illustration.
abstract final class AppColors {
  static const Color white = Color(0xFFFFFFFF);

  /// The brand indigo: the seed the whole scheme grows from, and the fill the
  /// launcher icon is painted in.
  ///
  /// Used directly rather than `colorScheme.primary`, which inverts per theme
  /// (deep in light, a pale periwinkle in dark). An app icon cannot follow the
  /// theme, so anything meant to read as *the icon* — the app mark, the
  /// splash — has to hold still with it.
  ///
  /// The artwork under `tool/branding/` is still the old teal, so until it is
  /// redrawn the app reads indigo inside and teal on the home screen. That is
  /// a missing drawing, not a value to change back.
  static const Color brand = Color(0xFF3730A3);

  // Status accents the seeded M3 scheme has no role for: `error` lives on the
  // scheme, but success and warning do not. Toasts (and later banners/chips)
  // read these instead of hardcoding a hex in the widget.
  static const Color success = Color(0xFF16A34A); // green 600
  static const Color warning = Color(0xFFD97706); // amber 600
}
