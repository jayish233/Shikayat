import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../runtime.dart';

abstract final class ShColors {
  static const background = Color(0xFFFAF9F5);
  static const foreground = Color(0xFF09090B);
  static const muted = Color(0xFFF4F4F5);
  static const mutedForeground = Color(0xFF71717A);
  static const border = Color(0xFFE4E4E7);
  static const primary = Color(0xFFC2410C);
  static const primarySoft = Color(0xFFFFF7ED);
  static const primaryTint = Color(0xFFFED7AA);
  static const success = Color(0xFF15803D);
  static const successSoft = Color(0xFFF0FDF4);
  static const successTint = Color(0xFFDCFCE7);
  static const warning = Color(0xFFD97706);
  static const warningSoft = Color(0xFFFFFBEB);
  static const warningTint = Color(0xFFFEF3C7);
  static const destructive = Color(0xFFDC2626);
  static const destructiveDeep = Color(0xFFB91C1C);
  static const destructiveSoft = Color(0xFFFEF2F2);
  static const info = Color(0xFF1D4ED8);
  static const infoSoft = Color(0xFFEFF6FF);
  static const zinc = Color(0xFF3F3F46);
}

abstract final class ShText {
  static const display = TextStyle(fontSize: 30, fontWeight: FontWeight.w700, height: 1.3);
  static const h1 = TextStyle(fontSize: 28, fontWeight: FontWeight.w700, height: 1.3);
  static const h2 = TextStyle(fontSize: 20, fontWeight: FontWeight.w600, height: 1.35);
  static const bodyLg = TextStyle(fontSize: 17, fontWeight: FontWeight.w400, height: 1.5);
  static const body = TextStyle(fontSize: 17, fontWeight: FontWeight.w400, height: 1.5);
  static const label = TextStyle(fontSize: 15, fontWeight: FontWeight.w600, height: 1.4);
  static const mono = TextStyle(fontSize: 16, fontWeight: FontWeight.w500, fontFamily: 'monospace');
}

/// Native language name. Each script needs its own face on web, where a
/// Devanagari theme font does not draw Tamil, Bengali, or Telugu.
TextStyle shScriptTitle(String code) {
  const base = ShText.h2;
  if (isFlutterTest) return base.copyWith(color: ShColors.foreground);
  final face = switch (code) {
    'ta' => GoogleFonts.notoSansTamil,
    'bn' => GoogleFonts.notoSansBengali,
    'te' => GoogleFonts.notoSansTelugu,
    'en' => GoogleFonts.inter,
    _ => GoogleFonts.notoSansDevanagari,
  };
  return face(textStyle: base, color: ShColors.foreground);
}

ThemeData shTheme(String locale) {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: ShColors.background,
    colorScheme: const ColorScheme.light(
      primary: ShColors.primary,
      onPrimary: Colors.white,
      surface: Colors.white,
      onSurface: ShColors.foreground,
      outline: ShColors.border,
      error: ShColors.destructive,
      secondaryContainer: ShColors.muted,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: ShColors.border),
      ),
    ),
  );
  if (isFlutterTest) return base;
  final textTheme = switch (locale) {
    'ta' => GoogleFonts.notoSansTamilTextTheme(base.textTheme),
    'bn' => GoogleFonts.notoSansBengaliTextTheme(base.textTheme),
    'te' => GoogleFonts.notoSansTeluguTextTheme(base.textTheme),
    'en' => GoogleFonts.interTextTheme(base.textTheme),
    _ => GoogleFonts.notoSansDevanagariTextTheme(base.textTheme),
  };
  return base.copyWith(textTheme: textTheme);
}
