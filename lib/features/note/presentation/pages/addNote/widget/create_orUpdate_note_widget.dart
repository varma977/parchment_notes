import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taskee/app/extension/size_extension.dart';
import 'package:taskee/app/extension/widget_padding_extension.dart';
import 'package:taskee/app/helper/title_field_validator.dart';
import 'package:taskee/app/theme/app_colors.dart';
import 'package:taskee/app/theme/app_typography.dart';
import 'package:taskee/features/note/domain/entities/note.dart';
import 'package:taskee/features/note/presentation/bloc/note_bloc.dart';
import 'package:taskee/features/note/presentation/bloc/note_event.dart';
import 'package:taskee/features/note/presentation/pages/addNote/widget/note_card.dart';
import 'package:taskee/features/widget/app_button.dart';

class CreateOrUpdateNoteWidget extends StatefulWidget {
  final Note? note;
  const CreateOrUpdateNoteWidget({super.key, this.note});

  @override
  State<CreateOrUpdateNoteWidget> createState() =>
      _CreateOrUpdateNoteWidgetState();
}

class _CreateOrUpdateNoteWidgetState extends State<CreateOrUpdateNoteWidget> {
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  final _form = GlobalKey<FormState>();

  String _selectedCategory = 'Personal';
  int _selectedStyleIndex = 0;

  final List<String> _categories = [
    'Work',
    'Personal',
    'Shopping',
    'Ideas',
    'Others',
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _noteController = TextEditingController(text: widget.note?.note ?? '');
    _selectedCategory = widget.note?.category ?? 'Personal';
    _selectedStyleIndex = widget.note?.styleIndex ?? 0;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Widget _buildCategorySelector() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Folder / Category',
          style: AppTypography.labelLg.copyWith(
            color: AppColors.getTextColor(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        10.kH,
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _categories.map((category) {
            final isSelected = _selectedCategory == category;
            return ChoiceChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedCategory = category;
                  });
                }
              },
              showCheckmark: false,
              labelStyle: AppTypography.labelMd.copyWith(
                color:
                    isSelected
                        ? (isDark ? Colors.black : Colors.white)
                        : AppColors.getTextColor(context),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              selectedColor:
                  isDark ? const Color(0xFFD4E157) : const Color(0xFF6A7712),
              backgroundColor:
                  isDark ? const Color(0xFF2E2E2A) : const Color(0xFFE4E2D0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              side: BorderSide.none,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStyleSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Background Style',
          style: AppTypography.labelLg.copyWith(
            color: AppColors.getTextColor(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        10.kH,
        SizedBox(
          height: 52,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: kNoteCardColors.length,
            itemBuilder: (context, index) {
              final color = kNoteCardColors[index];
              final isSelected = _selectedStyleIndex == index;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedStyleIndex = index;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border:
                          isSelected
                              ? Border.all(
                                color:
                                    Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? const Color(0xFFD4E157)
                                        : const Color(0xFF6A7712),
                                width: 3.5,
                              )
                              : Border.all(
                                color: Colors.black.withValues(alpha: 0.1),
                                width: 1,
                              ),
                    ),
                    child:
                        isSelected
                            ? const Icon(
                              Icons.check,
                              color: Color(0xFF1C1C18),
                              size: 20,
                            )
                            : null,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUpdating = widget.note != null;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Form(
            key: _form,
            child: ListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                20.kH,
                Text(
                  'Title',
                  style: AppTypography.labelLg.copyWith(
                    color: AppColors.getTextColor(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                10.kH,
                TextFormField(
                  controller: _titleController,
                  maxLines: 1,
                  validator: todoFieldValidator,
                  style: TextStyle(color: AppColors.getTextColor(context)),
                  decoration: InputDecoration(
                    hintText: 'Enter Note title ...',
                    hintStyle: AppTypography.bodyMd.copyWith(
                      color:
                          Theme.of(context).brightness == Brightness.dark
                              ? Colors.white38
                              : Colors.black38,
                    ),
                  ),
                ),
                30.kH,
                Text(
                  'Write a Note (Description)',
                  style: AppTypography.labelLg.copyWith(
                    color: AppColors.getTextColor(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                10.kH,
                TextFormField(
                  key: const Key('addTodo_title_textFormField'),
                  controller: _noteController,
                  maxLines: 5,
                  validator: noteFieldValidator,
                  style: TextStyle(color: AppColors.getTextColor(context)),
                  decoration: InputDecoration(
                    hintText: 'Type note details here ...',
                    hintStyle: AppTypography.bodyMd.copyWith(
                      color:
                          Theme.of(context).brightness == Brightness.dark
                              ? Colors.white38
                              : Colors.black38,
                    ),
                  ),
                ),
                30.kH,
                _buildCategorySelector(),
                30.kH,
                _buildStyleSelector(),
                50.kH,
                AppButton(
                  text: isUpdating ? 'Update Note' : 'Create Note',
                  onTap: () async {
                    if (_form.currentState!.validate()) {
                      if (isUpdating) {
                        _updateNote();
                      } else {
                        await _addNote();
                      }
                      if (context.mounted) context.pop();
                    }
                  },
                ),
                30.kH,
              ],
            ),
          ),
        ],
      ).paddingSymmetric(horizontal: 20),
    );
  }

  Future<void> _addNote() async {
    final note = Note(
      id: 0,
      title: _titleController.text.trim(),
      note: _noteController.text.trim(),
      createdAt: DateTime.now(),
      styleIndex: _selectedStyleIndex,
      category: _selectedCategory,
    );
    context.read<NoteBloc>().add(NoteItemAddedEvent(note));
  }

  Future<void> _updateNote() async {
    final note = Note(
      id: widget.note!.id,
      title: _titleController.text.trim(),
      note: _noteController.text.trim(),
      createdAt: DateTime.now(),
      styleIndex: _selectedStyleIndex,
      category: _selectedCategory,
    );
    context.read<NoteBloc>().add(NoteItemUpdatedEvent(note));
  }
}
