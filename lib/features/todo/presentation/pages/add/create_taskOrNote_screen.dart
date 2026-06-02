import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taskee/app/extension/size_extension.dart';
import 'package:taskee/app/extension/widget_padding_extension.dart';
import 'package:taskee/app/theme/app_colors.dart';
import 'package:taskee/app/theme/app_typography.dart';
import 'package:taskee/features/note/domain/entities/note.dart';
import 'package:taskee/features/note/presentation/bloc/note_bloc.dart';
import 'package:taskee/features/note/presentation/bloc/note_event.dart';
import 'package:taskee/features/note/presentation/pages/addNote/widget/create_orUpdate_note_widget.dart';
import 'package:taskee/features/shared/cubit/tab_cubit.dart';
import 'package:taskee/features/todo/domain/entities/todo.dart';
import 'package:taskee/features/todo/presentation/bloc/todo_bloc.dart';
import 'package:taskee/features/todo/presentation/bloc/todo_event.dart';
import 'package:taskee/features/widget/app_gradient.dart';

import 'widgets/create_orUpdate_task_widget.dart';

class CreateTaskOrNoteScreen extends StatefulWidget {
  final bool isUpdateTaskscreen;
  final Todo? todo;
  final Note? note;
  const CreateTaskOrNoteScreen({
    super.key,
    this.isUpdateTaskscreen = false,
    this.todo,
    this.note,
  });

  @override
  State<CreateTaskOrNoteScreen> createState() => _CreateTaskOrNoteScreenState();
}

class _CreateTaskOrNoteScreenState extends State<CreateTaskOrNoteScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    int initialIndex = context.read<TabCubit>().state;
    if (widget.todo != null) {
      initialIndex = 0;
    } else if (widget.note != null) {
      initialIndex = 1;
    }

    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: initialIndex,
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        context.read<TabCubit>().changeTab(_tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: AppGradient(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BackButton(
                  color: AppColors.getTextColor(context),
                ).paddingOnly(left: 20),
                Text(
                  widget.isUpdateTaskscreen ? 'Update' : 'Create',
                  style: AppTypography.h2.copyWith(
                    color: AppColors.getTextColor(context),
                  ),
                ),
                widget.isUpdateTaskscreen
                    ? IconButton(
                        onPressed: () => _showDeleteDialog(context),
                        icon: const Icon(
                          CupertinoIcons.delete,
                          color: AppColors.error,
                        ),
                      ).paddingOnly(right: 20)
                    : const SizedBox(width: 48 + 20),
              ],
            ),

            25.kH,

            if (!widget.isUpdateTaskscreen) ...[
              _buildTabBar(_tabController).paddingOnly(left: 20),
              15.kH,
            ],

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  CreateOrUpdateTaskWidget(todo: widget.todo),
                  CreateOrUpdateNoteWidget(note: widget.note),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar(TabController controller) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2E2E2A) : const Color(0xFFE4E2D0),
        borderRadius: BorderRadius.circular(30),
      ),
      child: IntrinsicWidth(
        child: TabBar(
          controller: controller,
          indicator: BoxDecoration(
            color: isDark ? const Color(0xFF4A4A38) : const Color(0xFFDCE2AA),
            borderRadius: BorderRadius.circular(30),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          labelStyle: AppTypography.labelLg.copyWith(
            fontWeight: FontWeight.bold,
          ),
          labelColor: AppColors.getTextColor(context),
          unselectedLabelColor: isDark ? Colors.white38 : Colors.black38,
          tabs: [
            Tab(text: 'TASK').paddingSymmetric(horizontal: 14),
            Tab(text: 'NOTE').paddingSymmetric(horizontal: 14),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isNote = widget.note != null;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.getBorderColor(context)),
        ),
        title: Text(
          isNote ? 'Delete Note' : 'Delete Task',
          style: TextStyle(
            color: AppColors.getTextColor(context),
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'This action cannot be undone.',
          style: AppTypography.bodyLg.copyWith(
            color: isDark ? Colors.white54 : Colors.black54,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (isNote) {
                context.read<TabCubit>().changeTab(1);
                context.read<NoteBloc>().add(
                  NoteItemDeletedEvent(widget.note!.id),
                );
              } else {
                context.read<TabCubit>().changeTab(0);
                context.read<TodoBloc>().add(
                  TodoItemDeletedEvent(widget.todo!.id),
                );
              }
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
