import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// A centralized typography system using Google Fonts — Outfit.

abstract final class AppTypography {
  AppTypography._();

  // ─── Base ────────────────────────────────────────────────────────────────

  static TextStyle _outfit({
    required double fontSize,
    required FontWeight fontWeight,
    double? height,
    double? letterSpacing,
  }) => GoogleFonts.outfit(
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: height ?? 1.4,
    letterSpacing: letterSpacing,
  );

  // ─── Display ─────────────────────────────────────────────────────────────

  static final TextStyle displayLg = _outfit(
    fontSize: 40,
    fontWeight: FontWeight.w800,
    height: 1.15,
    letterSpacing: -0.5,
  );

  /// 32px · Bold — Section titles
  static final TextStyle displayMd = _outfit(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.3,
  );

  // ─── Headings ─────────────────────────────────────────────────────────────

  /// 28px · Bold
  static final TextStyle h1 = _outfit(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
  );

  /// 24px · SemiBold
  static final TextStyle h2 = _outfit(
    fontSize: 24,
    fontWeight: FontWeight.w600,
  );

  static final TextStyle h3 = _outfit(
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );

  static final TextStyle h4 = _outfit(
    fontSize: 18,
    fontWeight: FontWeight.w500,
  );

  // ─── Body ─────────────────────────────────────────────────────────────────

  static final TextStyle bodyLg = _outfit(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.6,
  );

  /// 14px · Regular — Secondary body text
  static final TextStyle bodyMd = _outfit(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.6,
  );

  static final TextStyle bodySm = _outfit(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  // ─── Labels / UI ──────────────────────────────────────────────────────────

  /// 14px · SemiBold — Buttons, tabs, nav
  static final TextStyle labelLg = _outfit(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );

  /// 12px · Medium — Chips, badges, tags
  static final TextStyle labelMd = _outfit(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
  );

  static final TextStyle labelSm = _outfit(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.4,
  );

  // ─── Caption ──────────────────────────────────────────────────────────────

  static final TextStyle caption = _outfit(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: 0.2,
  );

  // ─── Theme Helper ─────────────────────────────────────────────────────────

  static TextTheme get textTheme => TextTheme(
    displayLarge: displayLg,
    displayMedium: displayMd,
    headlineLarge: h1,
    headlineMedium: h2,
    headlineSmall: h3,
    titleLarge: h4,
    bodyLarge: bodyLg,
    bodyMedium: bodyMd,
    bodySmall: bodySm,
    labelLarge: labelLg,
    labelMedium: labelMd,
    labelSmall: labelSm,
  );
}
