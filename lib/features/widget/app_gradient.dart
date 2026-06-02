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
                  Color(0xFF252320), // top-left: warm greying-brown
                  Color(0xFF070504), // top-right: near black
                  Color(0xFF160D0A), // bottom-left: dark brown
                  Color(0xFF48251A), // bottom-right: reddish warm
                ]
              : const [
                  Color(0xFFFAF9F5), // top-left: warm cream
                  Color(0xFFF4F3ED), // top-right: soft beige
                  Color(0xFFECEAE2), // bottom-left: vintage parchment
                  Color(0xFFE2DFD3), // bottom-right: rich sand
                ],
          stops: const [0.0, 0.35, 0.5, 1.0],
        ),
      ),
      child: SafeArea(bottom: false, child: child),
    );
  }
}
