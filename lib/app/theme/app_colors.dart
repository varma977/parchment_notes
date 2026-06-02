import 'package:flutter/material.dart';

/// Color palette for Taskee — supporting beautiful dark and light themes.
abstract final class AppColors {
  AppColors._();

  // ─── Custom Colors (Global/Theme-dependent Helpers) ───────────────────────
  static Color kLightGrey = const Color.fromARGB(15, 66, 66, 66);
  static Color kBlack = const Color.fromARGB(196, 0, 0, 0);
  static Color kOrange = Colors.orange;
  static Color kPureBlack = Colors.black;
  static Color kWhite = Colors.white;
  static Color kgrey = Colors.grey;

  // ─── Dynamic Helpers based on Theme Mode ─────────────────────────────────
  static Color getGreyCard(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF1E1E1E)
        : const Color(0xFFFFFFFF);
  }

  static Color getBorderColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF2A2A2A)
        : const Color(0xFFE2E0D5);
  }

  static Color getTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : const Color(0xFF1C1C18);
  }

  static Color getWhiteOrBlack(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black;
  }

  // ─── Dark Theme Tokens ────────────────────────────────────────────────────
  static const Color background = Color(0xFF1A1A18);
  static const Color surface = Color(0xFF242420);
  static const Color surfaceVariant = Color(0xFF2E2E2A);
  static const Color accent = Color(0xFFD4E157);
  static const Color accentMuted = Color(0xFF4A4A38);
  static const Color textPrimary = Color(0xFFF0F0EC);
  static const Color textSecondary = Color(0xFFAAADA0);
  static const Color textMuted = Color(0xFF666860);

  // ─── Light Theme Tokens ───────────────────────────────────────────────────
  static const Color backgroundLight = Color(0xFFF5F4EE);
  static const Color surfaceLight = Color(0xFFEFEEDB);
  static const Color surfaceVariantLight = Color(0xFFE4E2D0);
  static const Color accentLight = Color(0xFF6A7712);
  static const Color accentMutedLight = Color(0xFFDCE2AA);
  static const Color textPrimaryLight = Color(0xFF1C1C18);
  static const Color textSecondaryLight = Color(0xFF5A5C52);
  static const Color textMutedLight = Color(0xFF8B8D80);

  // ─── Semantic ─────────────────────────────────────────────────────────────
  static const Color error = Color(0xFFCF6679);
  static const Color success = Color(0xFF81C784);
  static const Color warning = Color(0xFFFFB74D);
}
