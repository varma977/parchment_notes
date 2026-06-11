import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taskee/app/extension/context_extension.dart';
import 'package:taskee/app/extension/widget_padding_extension.dart';
import 'package:taskee/app/helper/app_utils.dart';
import 'package:taskee/app/theme/app_assets.dart';
import 'package:taskee/app/theme/app_colors.dart';
import 'package:taskee/app/theme/app_typography.dart';
import 'package:taskee/features/focus/presentation/pages/focus_screen.dart';
import 'package:taskee/features/todo/domain/entities/todo.dart';
import 'package:taskee/features/todo/presentation/bloc/todo_bloc.dart';
import 'package:taskee/features/todo/presentation/bloc/todo_event.dart';
import 'package:taskee/features/todo/presentation/bloc/todo_state.dart';
import 'package:taskee/features/todo/presentation/pages/add/create_taskOrNote_screen.dart';
import 'package:taskee/features/todo/presentation/pages/home/widget/todo_list_item.dart';

class TaskWidget extends StatelessWidget {
  final String selectedCategory;
  final String searchQuery;

  const TaskWidget({
    super.key,
    required this.selectedCategory,
    this.searchQuery = '',
  });

  void onClickUndo(Todo todo, BuildContext context) {
    context.read<TodoBloc>().add(TodoItemUndoDeletedEvent(todo));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoBloc, TodoState>(
      builder: (context, state) {
        if (state is TodoLoadingState) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is TodoLoadedState) {
          final allTodos = state.todoModel.todoList;
          final byCat = selectedCategory == 'All'
              ? allTodos
              : allTodos
                  .where((todo) => todo.category == selectedCategory)
                  .toList();

          final q = searchQuery.trim().toLowerCase();
          final filteredTodos = q.isEmpty
              ? byCat
              : byCat
                  .where((t) => t.title.toLowerCase().contains(q))
                  .toList();

          if (filteredTodos.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    AppAssets.noDataImg,
                    height: context.screenHeight * .25,
                  ),
                  if (q.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'No tasks match "$searchQuery"',
                      style: AppTypography.bodyMd.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ],
              ),
            );
          }

          final pending = filteredTodos.where((t) => !t.isCompleted).length;
          final done = filteredTodos.where((t) => t.isCompleted).length;

          return ListView(
            padding: pagePadding,
            children: [
              _StatsBar(pending: pending, done: done),
              const SizedBox(height: 4),
              ...filteredTodos.map(
                (todo) => TodoListItem(
                  todo: todo,
                  onClickItem: () {
                    context.gotTo(
                      CreateTaskOrNoteScreen(
                        todo: todo,
                        isUpdateTaskscreen: true,
                      ),
                    );
                  },
                  onClickDelete: () {
                    context
                        .read<TodoBloc>()
                        .add(TodoItemDeletedEvent(todo.id));
                    AppUtils.showSnackBar(
                      context: context,
                      message: '${todo.title} deleted',
                      label: 'Undo',
                      onPress: () => onClickUndo(todo, context),
                    );
                  },
                  onToggleComplete: () {
                    context
                        .read<TodoBloc>()
                        .add(TodoItemToggleCompletedEvent(todo));
                  },
                  onStartFocus: () {
                    context.gotTo(FocusScreen(taskTitle: todo.title));
                  },
                ),
              ),
            ],
          );
        }
        return Text('State: ${state.runtimeType}');
      },
    );
  }
}

class _StatsBar extends StatelessWidget {
  const _StatsBar({required this.pending, required this.done});

  final int pending;
  final int done;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.getGreyCard(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.getBorderColor(context)),
      ),
      child: Row(
        children: [
          _StatChip(
            icon: Icons.radio_button_unchecked_rounded,
            label: '$pending pending',
            color: isDark ? const Color(0xFFFFB74D) : const Color(0xFFE65100),
          ),
          const SizedBox(width: 16),
          _StatChip(
            icon: Icons.check_circle_outline_rounded,
            label: '$done done',
            color: isDark ? const Color(0xFF81C784) : const Color(0xFF2E7D32),
          ),
          const Spacer(),
          if (pending + done > 0)
            _ProgressPill(done: done, total: pending + done),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 5),
        Text(
          label,
          style: AppTypography.bodySm.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ProgressPill extends StatelessWidget {
  const _ProgressPill({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final pct = done / total;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 64,
      height: 6,
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceVariant : AppColors.surfaceVariantLight,
        borderRadius: BorderRadius.circular(99),
      ),
      child: FractionallySizedBox(
        widthFactor: pct,
        alignment: Alignment.centerLeft,
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.accent : AppColors.accentLight,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
      ),
    );
  }
}
