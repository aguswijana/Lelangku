import 'package:flutter/material.dart';

class LelangKuTokens {
  LelangKuTokens._();

  static const Color backdrop = Color(0xFFE7E5DE);
  static const Color canvas = Color(0xFFF4F3EE);
  static const Color surfaceLow = Color(0xFFECEBE6);
  static const Color primary = Color(0xFF14534A);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color extended = Color(0xFFB45309);
  static const Color hairline = Color(0xFFDCDAD2);
  static const Color ink = Color(0xFF1A1C1B);
  static const Color inkMuted = Color(0xFF6B6E6B);

  static const TextStyle tabularMono = TextStyle(
    fontFamily: 'monospace',
    fontFeatures: [FontFeature.tabularFigures()],
  );
}

ThemeData buildLelangKuTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: LelangKuTokens.canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: LelangKuTokens.primary,
      primary: LelangKuTokens.primary,
      onPrimary: LelangKuTokens.onPrimary,
      surface: LelangKuTokens.canvas,
      onSurface: LelangKuTokens.ink,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: LelangKuTokens.canvas,
      foregroundColor: LelangKuTokens.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    dividerTheme: const DividerThemeData(
      color: LelangKuTokens.hairline,
      thickness: 1,
      space: 1,
    ),
  );
}