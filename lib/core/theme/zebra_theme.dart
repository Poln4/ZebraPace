import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// The colours that change between the normal look and High contrast
/// (Settings → High contrast, or the phone's Increase Contrast setting).
/// Contrast ratios are measured against bg, paper and white; WCAG AA asks
/// 4.5:1 for text and 3:1 for edges, AAA asks 7:1 for text.
class ZebraPalette {
  const ZebraPalette({
    required this.black,
    required this.bg,
    required this.paper,
    required this.brandTealText,
    required this.success,
    required this.secondaryText,
    required this.danger,
    required this.edge,
  });

  final Color black;
  final Color bg;
  final Color paper;
  final Color brandTealText;
  final Color success;
  final Color secondaryText;
  final Color danger;
  final Color edge;

  /// Palette ported from app.py — a muted sage-teal, warm cream paper —
  /// with captions, teal text, success and danger lifted to at least AA
  /// (2026-12-03): they were 2.9–3.5:1.
  static const normal = ZebraPalette(
    black: Color(0xFF2B2420), // warm near-black, 13.4:1 on bg
    bg: Color(0xFFF6EFE3), // warm cream page background
    paper: Color(0xFFFFFCF6), // warm off-white for cards/forms
    brandTealText: Color(0xFF2E6B61), // 5.4:1 on bg
    success: Color(0xFF23704A), // 5.3:1 on bg (was 2F8F5B, 3.5:1)
    secondaryText: Color(0xFF6B6259), // 5.2:1 on bg (system grey was 2.9:1)
    danger: Color(0xFFB3261E), // 5.7:1 on bg (system red was 3.1:1)
    edge: Color(0xFFE6D9C3), // card borders: soft on purpose
  );

  /// Pure white backgrounds, pure black text, every text colour at 7:1 or
  /// more and card edges at 7:1, so cards stay distinct on white.
  static const highContrast = ZebraPalette(
    black: Color(0xFF000000),
    bg: Color(0xFFFFFFFF),
    paper: Color(0xFFFFFFFF),
    brandTealText: Color(0xFF1B4740), // 10.4:1
    success: Color(0xFF1A5236), // 9.1:1
    secondaryText: Color(0xFF3A332D), // 12.4:1
    danger: Color(0xFF8C1A13), // 9.2:1
    edge: Color(0xFF5A4E42), // 8.1:1
  );
}

/// The app's colours. Fills (brandTeal, teal, sand, cardBorder) are the
/// same in both looks: near-black text on them already reaches 5.5–12.7:1.
/// Everything that is text or an edge comes from the active [ZebraPalette].
class ZebraColors {
  ZebraColors._();

  static ZebraPalette _palette = ZebraPalette.normal;

  static bool get highContrast => identical(_palette, ZebraPalette.highContrast);

  /// Switches the palette. Widgets read colours when they build, so the
  /// caller rebuilds the app afterwards (app.dart).
  static void useHighContrast(bool on) =>
      _palette = on ? ZebraPalette.highContrast : ZebraPalette.normal;

  static Color get black => _palette.black;
  static Color get bg => _palette.bg;
  static Color get paper => _palette.paper;

  /// For small text, links and icons in teal. [brandTeal] itself is only
  /// 2.9:1 on bg: use it for fills, chart lines and selection outlines.
  static Color get brandTealText => _palette.brandTealText;
  static Color get success => _palette.success;

  /// Captions, hints and other secondary text (instead of the system grey).
  static Color get secondaryText => _palette.secondaryText;

  /// Errors and destructive actions (instead of the system red).
  static Color get danger => _palette.danger;

  /// Card and field borders. [cardBorder] stays the soft fill colour.
  static Color get edge => _palette.edge;

  static const white = Color(0xFFFFFFFF);
  static const brandTeal = Color(0xFF4A9B8E); // signature accent / primary fill
  static const teal = Color(0xFF6E8B5E); // secondary accent / chart series
  static const sand = Color(0xFFE8C39E); // tertiary accent / chart series
  static const cardBorder = Color(0xFFE6D9C3); // soft fill (chips, quiet buttons)

  static const primary = brandTeal;
  static const accent = sand;

  /// Text on any fill in this palette, in both looks: pure black clears
  /// WCAG AA on all of them (brandTeal 6.4:1, teal 5.5:1, sand 12.7:1).
  /// The warm near-black body text only reaches 4.0:1 on teal, and white
  /// mostly fails.
  static const onColor = Color(0xFF000000);
}

class ZebraLayout {
  ZebraLayout._();

  /// Widest the app's content column gets on large (desktop web) windows.
  static const maxContentWidth = 720.0;
}

class ZebraTheme {
  ZebraTheme._();

  static TextTheme _textTheme(Color body, Color heading) {
    return TextTheme(
      displayLarge: GoogleFonts.fraunces(color: heading, fontWeight: FontWeight.w600),
      headlineMedium: GoogleFonts.fraunces(color: heading, fontWeight: FontWeight.w600),
      titleLarge: GoogleFonts.fraunces(color: heading, fontWeight: FontWeight.w600),
      bodyMedium: GoogleFonts.nunito(color: body),
      bodyLarge: GoogleFonts.nunito(color: body),
      labelLarge: GoogleFonts.nunito(color: body, fontWeight: FontWeight.w700),
    );
  }

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: ZebraColors.bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: ZebraColors.brandTeal,
          brightness: Brightness.light,
          surface: ZebraColors.paper,
        ),
        textTheme: _textTheme(ZebraColors.black, ZebraColors.black),
        cardTheme: CardThemeData(
          color: ZebraColors.paper,
          elevation: 0,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: ZebraColors.cardBorder),
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: ZebraColors.bg,
          foregroundColor: ZebraColors.black,
          elevation: 0,
        ),
      );

  static CupertinoThemeData get cupertino => CupertinoThemeData(
        brightness: Brightness.light,
        primaryColor: ZebraColors.brandTeal,
        // CupertinoButton.filled() paints its text in this color. Left
        // unset it defaults to white, which only reaches ~3.3:1 contrast
        // against brandTeal (fails WCAG AA's 4.5:1 for normal text) — black
        // clears 6.4:1. See ZebraColors.onColor.
        primaryContrastingColor: ZebraColors.onColor,
        scaffoldBackgroundColor: ZebraColors.bg,
        barBackgroundColor: ZebraColors.paper,
        textTheme: CupertinoTextThemeData(
          textStyle: GoogleFonts.nunito(color: ZebraColors.black),
          navTitleTextStyle: GoogleFonts.fraunces(
            color: ZebraColors.black,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
          navLargeTitleTextStyle: GoogleFonts.fraunces(
            color: ZebraColors.black,
            fontWeight: FontWeight.w600,
            fontSize: 34,
          ),
        ),
      );
}
