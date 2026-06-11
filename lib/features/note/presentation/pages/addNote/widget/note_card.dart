import 'package:flutter/material.dart';
import 'package:taskee/app/extension/capital_firstletter_extension.dart';
import 'package:taskee/app/helper/category_utils.dart';
import 'package:taskee/app/theme/app_typography.dart';
import 'package:taskee/features/note/domain/entities/note.dart';

const List<Color> kNoteCardColors = [
  Color(0xFFEEF0FF), // 0: Soft Indigo
  Color(0xFFFFF4EE), // 1: Warm Peach
  Color(0xFFEDF9F6), // 2: Mint Teal
  Color(0xFFF5EEFF), // 3: Soft Lavender
  Color(0xFFFFF0F3), // 4: Rose Blush
  Color(0xFFFFFCEA), // 5: Warm Cream
];

class NoteCard extends StatelessWidget {
  final Note note;
  final double cardW;
  final double cardH;
  final VoidCallback onDelete;

  const NoteCard({
    super.key,
    required this.note,
    required this.cardW,
    required this.cardH,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final styleIndex = note.styleIndex;
    final cardColor =
        (styleIndex >= 0 && styleIndex < kNoteCardColors.length)
            ? kNoteCardColors[styleIndex]
            : kNoteCardColors[0];

    const textColor = Color(0xFF0F0E23);
    final mutedTextColor = textColor.withValues(alpha: 0.5);

    return Container(
      width: cardW,
      height: cardH,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C5CE7).withValues(alpha: 0.15),
            blurRadius: 32,
            offset: const Offset(0, 16),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: CategoryUtils.getColor(note.category)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        CategoryUtils.getIcon(note.category),
                        color: CategoryUtils.getColor(note.category),
                        size: 13,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        note.category,
                        style: AppTypography.labelMd.copyWith(
                          color: CategoryUtils.getColor(note.category),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: textColor.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.sticky_note_2_outlined,
                    color: mutedTextColor,
                    size: 18,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            if (note.title.isNotEmpty) ...[
              Text(
                note.title.capitalizeFirst(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.h3.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
            ],

            Expanded(
              child: Text(
                note.note.capitalizeFirst(),
                style: AppTypography.bodyLg.copyWith(
                  color: textColor.withValues(alpha: 0.75),
                  height: 1.55,
                ),
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDate(note.createdAt),
                  style: AppTypography.bodySm.copyWith(
                    color: mutedTextColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C5CE7).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.swipe_left_alt_rounded,
                        size: 14,
                        color: const Color(0xFF6C5CE7),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'swipe',
                        style: AppTypography.labelMd.copyWith(
                          color: const Color(0xFF6C5CE7),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Today';
    final now = DateTime.now();
    if (dt.day == now.day && dt.month == now.month && dt.year == now.year) {
      return 'Today';
    }
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
