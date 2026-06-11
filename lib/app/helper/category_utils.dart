import 'package:flutter/material.dart';

abstract final class CategoryUtils {
  static IconData getIcon(String category) {
    switch (category.toLowerCase()) {
      case 'work':
        return Icons.work_outline_rounded;
      case 'personal':
        return Icons.person_outline_rounded;
      case 'shopping':
        return Icons.shopping_cart_outlined;
      case 'ideas':
        return Icons.lightbulb_outline_rounded;
      case 'all':
        return Icons.grid_view_rounded;

      default:
        return Icons.folder_outlined;
    }
  }

  static Color getColor(String category) {
    switch (category.toLowerCase()) {
      case 'work':
        return const Color(0xFF42A5F5);
      case 'personal':
        return const Color(0xFFFFB74D);
      case 'shopping':
        return const Color(0xFFF06292);
      case 'ideas':
        return const Color(0xFFBA68C8);
      default:
        return const Color(0xFF81C784);
    }
  }
}