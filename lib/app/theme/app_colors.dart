import 'package:flutter/material.dart';

abstract final class AppColors {
  AppColors._();

  // ─── Dark Theme Tokens ────────────────────────────────────────────────────
  static const Color background = Color(0xFF0D0C1A);
  static const Color surface = Color(0xFF141228);
  static const Color surfaceVariant = Color(0xFF1E1B38);
  static const Color accent = Color(0xFFA29BFE);       // soft amethyst
  static const Color accentMuted = Color(0xFF2D2660);
  static const Color textPrimary = Color(0xFFECE9FF);
  static const Color textSecondary = Color(0xFF8B87D4);
  static const Color textMuted = Color(0xFF5B5880);

  // ─── Light Theme Tokens ───────────────────────────────────────────────────
  static const Color backgroundLight = Color(0xFFFAFBFF);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceVariantLight = Color(0xFFEEEEFF);
  static const Color accentLight = Color(0xFF6C5CE7);  // deep amethyst
  static const Color accentMutedLight = Color(0xFFDDD8FF);
  static const Color textPrimaryLight = Color(0xFF0F0E23);
  static const Color textSecondaryLight = Color(0xFF4A4680);
  static const Color textMutedLight = Color(0xFF8A87B8);

  // ─── Semantic ─────────────────────────────────────────────────────────────
  static const Color error = Color(0xFFFF6B8A);
  static const Color success = Color(0xFF67C4A0);
  static const Color warning = Color(0xFFF5B971);

  // ─── Dynamic Helpers ──────────────────────────────────────────────────────
  static Color getGreyCard(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? surface
        : surfaceLight;
  }

  static Color getBorderColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF201C42)
        : const Color(0xFFE0DEFF);
  }

  static Color getTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? textPrimary
        : textPrimaryLight;
  }

  static Color getAccent(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? accent
        : accentLight;
  }

  static Color getSurfaceVariant(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? surfaceVariant
        : surfaceVariantLight;
  }

  // ─── Legacy aliases (kept for compatibility) ──────────────────────────────
  static Color kLightGrey = const Color.fromARGB(15, 66, 66, 66);
  static Color kBlack = const Color.fromARGB(196, 0, 0, 0);
  static Color kOrange = Colors.orange;
  static Color kPureBlack = Colors.black;
  static Color kWhite = Colors.white;
  static Color kgrey = Colors.grey;

  static Color getWhiteOrBlack(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black;
  }
}
