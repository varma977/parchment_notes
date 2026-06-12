import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taskee/app/extension/capital_firstletter_extension.dart';
import 'package:taskee/app/extension/context_extension.dart';
import 'package:taskee/app/helper/app_utils.dart';
import 'package:taskee/app/helper/category_utils.dart';
import 'package:taskee/app/theme/app_assets.dart';
import 'package:taskee/app/theme/app_colors.dart';
import 'package:taskee/app/theme/app_typography.dart';
import 'package:taskee/features/focus/presentation/pages/focus_screen.dart';
import 'package:taskee/features/todo/domain/entities/todo.dart';
import 'package:taskee/features/todo/presentation/bloc/todo_bloc.dart';
import 'package:taskee/features/todo/presentation/bloc/todo_event.dart';
import 'package:taskee/features/todo/presentation/bloc/todo_state.dart';
import 'package:taskee/features/todo/presentation/pages/add/create_taskOrNote_screen.dart';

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

  void _deleteTodo(BuildContext context, Todo todo) {
    context.read<TodoBloc>().add(TodoItemDeletedEvent(todo.id));
    AppUtils.showSnackBar(
      context: context,
      message: '${todo.title} deleted',
      label: 'Undo',
      onPress: () => onClickUndo(todo, context),
    );
  }

  void _showTaskActions(BuildContext context, Todo todo) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.surface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.getTextColor(context).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 8),
            if (!todo.isCompleted)
              ListTile(
                leading: Icon(
                  Icons.play_circle_outline_rounded,
                  color: AppColors.getAccent(context),
                ),
                title: Text(
                  'Focus on this task',
                  style: AppTypography.bodyLg.copyWith(
                    color: AppColors.getTextColor(context),
                  ),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  context.gotTo(FocusScreen(taskTitle: todo.title));
                },
              ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.error),
              title: Text(
                'Delete task',
                style: AppTypography.bodyLg.copyWith(color: AppColors.error),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                _deleteTodo(context, todo);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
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

          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.25,
            ),
            itemCount: filteredTodos.length,
            itemBuilder: (context, index) {
              final todo = filteredTodos[index];
              return _TaskCard(
                todo: todo,
                onTap: () => context.gotTo(
                  CreateTaskOrNoteScreen(
                    todo: todo,
                    isUpdateTaskscreen: true,
                  ),
                ),
                onLongPress: () => _showTaskActions(context, todo),
                onToggleComplete: () => context
                    .read<TodoBloc>()
                    .add(TodoItemToggleCompletedEvent(todo)),
              );
            },
          );
        }
        return Text('State: ${state.runtimeType}');
      },
    );
  }
}

/// Reference-style grid card — category icon, circular check, title, due.
class _TaskCard extends StatelessWidget {
  final Todo todo;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onToggleComplete;

  const _TaskCard({
    required this.todo,
    required this.onTap,
    required this.onLongPress,
    required this.onToggleComplete,
  });

  bool get _isOverdue =>
      !todo.isCompleted && todo.dueAt.isBefore(DateTime.now());

  String _dueLabel(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final timeStr = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(todo.dueAt),
      alwaysUse24HourFormat: MediaQuery.of(context).alwaysUse24HourFormat,
    );

    if (!todo.isCompleted) {
      final now = DateTime.now();
      if (todo.dueAt.isBefore(now)) return 'Overdue · $timeStr';

      final today = DateTime(now.year, now.month, now.day);
      final tomorrow = today.add(const Duration(days: 1));
      final dueDay =
          DateTime(todo.dueAt.year, todo.dueAt.month, todo.dueAt.day);

      if (dueDay == today) return 'Today · $timeStr';
      if (dueDay == tomorrow) return 'Tomorrow · $timeStr';
    }

    return '${localizations.formatShortDate(todo.dueAt)} · $timeStr';
  }

  @override
  Widget build(BuildContext context) {
    final categoryColor = CategoryUtils.getColor(todo.category);
    final isOverdue = _isOverdue;
    final textColor = AppColors.getTextColor(context);

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.getGreyCard(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isOverdue
                ? AppColors.error.withValues(alpha: 0.45)
                : AppColors.getBorderColor(context),
            width: isOverdue ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: categoryColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    CategoryUtils.getIcon(todo.category),
                    size: 16,
                    color: categoryColor,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: onToggleComplete,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: todo.isCompleted
                          ? AppColors.getAccent(context)
                          : Colors.transparent,
                      border: Border.all(
                        color: todo.isCompleted
                            ? AppColors.getAccent(context)
                            : textColor.withValues(alpha: 0.35),
                        width: 1.6,
                      ),
                    ),
                    child: todo.isCompleted
                        ? Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: Theme.of(context).brightness ==
                                    Brightness.dark
                                ? AppColors.background
                                : Colors.white,
                          )
                        : null,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              todo.title.capitalizeFirst(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.h4.copyWith(
                fontSize: 16,
                height: 1.25,
                color: todo.isCompleted
                    ? textColor.withValues(alpha: 0.4)
                    : textColor,
                decoration:
                    todo.isCompleted ? TextDecoration.lineThrough : null,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _dueLabel(context),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySm.copyWith(
                color: isOverdue
                    ? AppColors.error
                    : textColor.withValues(alpha: 0.45),
                fontWeight: isOverdue ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
