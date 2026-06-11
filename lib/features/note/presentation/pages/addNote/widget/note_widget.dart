import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taskee/app/extension/context_extension.dart';
import 'package:taskee/app/theme/app_assets.dart';
import 'package:taskee/app/theme/app_colors.dart';
import 'package:taskee/app/theme/app_typography.dart';
import 'package:taskee/app/helper/category_utils.dart';
import 'package:taskee/features/note/domain/entities/note.dart';
import 'package:taskee/features/note/presentation/bloc/note_bloc.dart';
import 'package:taskee/features/note/presentation/bloc/note_state.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:taskee/features/note/presentation/pages/addNote/widget/note_card.dart';
import 'package:taskee/features/todo/presentation/pages/add/create_taskOrNote_screen.dart';

class NoteWidget extends StatefulWidget {
  final String selectedCategory;
  final String searchQuery;

  const NoteWidget({
    super.key,
    required this.selectedCategory,
    this.searchQuery = '',
  });

  @override
  State<NoteWidget> createState() => _NoteWidgetState();
}

class _NoteWidgetState extends State<NoteWidget> {
  final CardSwiperController _controller = CardSwiperController();
  bool _isListView = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Note> _filterNotes(List<Note> notes) {
    var result = widget.selectedCategory == 'All'
        ? notes
        : notes.where((n) => n.category == widget.selectedCategory).toList();

    final q = widget.searchQuery.trim().toLowerCase();
    if (q.isNotEmpty) {
      result = result
          .where(
            (n) =>
                n.title.toLowerCase().contains(q) ||
                n.note.toLowerCase().contains(q),
          )
          .toList();
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasSearch = widget.searchQuery.trim().isNotEmpty;
    final showList = _isListView || hasSearch;

    return BlocBuilder<NoteBloc, NoteState>(
      builder: (context, state) {
        if (state is NoteLoadingState) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is NoteLoadedState) {
          final notes = _filterNotes(state.noteModel.noteList);

          if (notes.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    AppAssets.noDataImg,
                    height: context.screenHeight * .2,
                  ),
                  if (hasSearch) ...[
                    const SizedBox(height: 12),
                    Text(
                      'No notes match "${widget.searchQuery}"',
                      style: AppTypography.bodyMd.copyWith(
                        color: isDark
                            ? AppColors.textSecondary
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ],
              ),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text(
                      '${notes.length} note${notes.length == 1 ? '' : 's'}',
                      style: AppTypography.bodySm.copyWith(
                        color: isDark
                            ? AppColors.textMuted
                            : AppColors.textMutedLight,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => setState(() => _isListView = !_isListView),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.surfaceVariant
                              : AppColors.surfaceVariantLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _isListView
                                  ? Icons.style_rounded
                                  : Icons.view_list_rounded,
                              size: 15,
                              color: isDark
                                  ? AppColors.accent
                                  : AppColors.accentLight,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              _isListView ? 'Cards' : 'List',
                              style: AppTypography.labelMd.copyWith(
                                color: isDark
                                    ? AppColors.accent
                                    : AppColors.accentLight,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: showList
                    ? _buildListView(notes)
                    : _buildSwipeView(notes),
              ),
            ],
          );
        }

        return const Text('Something went wrong!');
      },
    );
  }

  Widget _buildListView(List<Note> notes) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        return _NoteListItem(
          note: note,
          onTap: () => context.gotTo(
            CreateTaskOrNoteScreen(note: note, isUpdateTaskscreen: true),
          ),
        );
      },
    );
  }

  Widget _buildSwipeView(List<Note> notes) {
    final size = MediaQuery.of(context).size;
    final cardW = size.width * 0.5;
    final cardH = size.height * 0.4;

    return CardSwiper(
      controller: _controller,
      cardsCount: notes.length,
      isLoop: true,
      numberOfCardsDisplayed: notes.length.clamp(1, 3),
      maxAngle: 50,
      threshold: 50,
      padding: const EdgeInsets.only(
        left: 40,
        bottom: 120,
        right: 40,
        top: 20,
      ),
      cardBuilder: (context, index, pX, pY) {
        final note = notes[index];
        return GestureDetector(
          onTap: () => context.gotTo(
            CreateTaskOrNoteScreen(note: note, isUpdateTaskscreen: true),
          ),
          child: NoteCard(
            note: note,
            cardW: cardW,
            cardH: cardH,
            onDelete: () {},
          ),
        );
      },
      onSwipe: (previousIndex, currentIndex, direction) => true,
    );
  }
}

class _NoteListItem extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;

  const _NoteListItem({required this.note, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final catColor = CategoryUtils.getColor(note.category);
    final cardColor =
        (!isDark &&
                note.styleIndex >= 0 &&
                note.styleIndex < kNoteCardColors.length)
            ? kNoteCardColors[note.styleIndex]
            : null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.surface
              : (cardColor ?? AppColors.surfaceLight),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.getBorderColor(context)),
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 52,
              decoration: BoxDecoration(
                color: catColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (note.title.isNotEmpty)
                    Text(
                      note.title,
                      style: AppTypography.labelLg.copyWith(
                        color: AppColors.getTextColor(context),
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 3),
                  Text(
                    note.note,
                    style: AppTypography.bodySm.copyWith(
                      color: isDark
                          ? AppColors.textSecondary
                          : AppColors.textSecondaryLight,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        CategoryUtils.getIcon(note.category),
                        size: 11,
                        color: catColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        note.category,
                        style: AppTypography.labelMd.copyWith(
                          color: catColor,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: isDark ? AppColors.textMuted : AppColors.textMutedLight,
            ),
          ],
        ),
      ),
    );
  }
}
