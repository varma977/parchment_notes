import 'package:flutter/material.dart';

class AppGradient extends StatelessWidget {
  final Widget child;
  const AppGradient({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: double.infinity,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [
                  Color(0xFF0D0C1A), // deep violet-black
                  Color(0xFF060516), // near-black indigo
                  Color(0xFF120A28), // rich amethyst dark
                  Color(0xFF1C0F3C), // deep purple accent
                ]
              : const [
                  Color(0xFFFAFBFF), // near white, cool
                  Color(0xFFF5F4FF), // light lavender
                  Color(0xFFEEECFF), // soft violet tint
                  Color(0xFFE6E2FF), // lavender wash
                ],
          stops: const [0.0, 0.35, 0.6, 1.0],
        ),
      ),
      child: SafeArea(bottom: false, child: child),
    );
  }
}
