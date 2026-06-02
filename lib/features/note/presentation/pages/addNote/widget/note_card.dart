import 'package:flutter/material.dart';
import 'package:taskee/app/extension/capital_firstletter_extension.dart';
import 'package:taskee/features/note/domain/entities/note.dart';
import 'package:taskee/app/theme/app_typography.dart';

const List<Color> kNoteCardColors = [
  Color(0xFFE8ECC8), // 0: Warm Olive Gold (default)
  Color(0xFFFFECE0), // 1: Warm Peach Cream
  Color(0xFFE3F2FD), // 2: Cool Sky Blue
  Color(0xFFF3E5F5), // 3: Lavender Purple
  Color(0xFFFFF0F5), // 4: Rose Pink
  Color(0xFFE8F5E9), // 5: Mint Sage Green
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

    const textColor = Color(0xFF1C1C18); // Charcoal for high readability
    final mutedTextColor = textColor.withValues(alpha: 0.6);

    return Container(
      width: cardW,
      height: cardH,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: cardColor.withValues(alpha: 0.4),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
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
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: textColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.folder_open_rounded, color: mutedTextColor, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        note.category,
                        style: AppTypography.labelMd.copyWith(
                          color: textColor,
                          fontWeight: FontWeight.bold,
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
                  child: Icon(Icons.sticky_note_2_outlined, color: mutedTextColor, size: 18),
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
                  color: textColor.withValues(alpha: 0.8),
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
                    border: Border.all(color: textColor.withValues(alpha: 0.15)),
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.swipe_left_alt_rounded, size: 14, color: textColor),
                      const SizedBox(width: 4),
                      Text(
                        'swipe',
                        style: AppTypography.labelMd.copyWith(
                          color: textColor,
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
