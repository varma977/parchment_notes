import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:taskee/app/extension/capital_firstletter_extension.dart';
import 'package:taskee/app/extension/size_extension.dart';
import 'package:taskee/app/theme/app_colors.dart';
import 'package:taskee/app/theme/app_typography.dart';
import 'package:taskee/features/todo/domain/entities/todo.dart';

import '../../../../../../app/helper/category_utils.dart';

class TodoListItem extends StatelessWidget {
  final Todo todo;
  final VoidCallback onClickItem;
  final VoidCallback onClickDelete;
  final VoidCallback onToggleComplete;
  final VoidCallback? onStartFocus;

  const TodoListItem({
    required this.todo,
    required this.onClickItem,
    required this.onClickDelete,
    required this.onToggleComplete,
    this.onStartFocus,
    super.key,
  });

  bool get _isOverdue =>
      !todo.isCompleted && todo.dueAt.isBefore(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final dueLabel = _dueLabel(context, todo.dueAt);
    final categoryColor = CategoryUtils.getColor(todo.category);
    final isOverdue = _isOverdue;

    return Dismissible(
      key: Key('deleted_todo_${todo.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onClickDelete(),
      background: Container(
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(CupertinoIcons.delete, color: Colors.white),
      ),
      child: GestureDetector(
        onTap: onClickItem,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.getGreyCard(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isOverdue
                  ? AppColors.error.withValues(alpha: 0.45)
                  : AppColors.getBorderColor(context),
              width: isOverdue ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isOverdue
                    ? AppColors.error.withValues(alpha: 0.06)
                    : Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              8.kW,
              Transform.scale(
                scale: 1.2,
                child: Checkbox(
                  value: todo.isCompleted,
                  onChanged: (_) => onToggleComplete(),
                  activeColor: Theme.of(context).colorScheme.primary,
                  checkColor: Theme.of(context).brightness == Brightness.dark
                      ? Colors.black
                      : Colors.white,
                  side: BorderSide(
                    color: AppColors.getTextColor(context).withValues(alpha: .5),
                    width: 1.5,
                  ),
                  shape: const CircleBorder(),
                ),
              ),
              8.kW,
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        todo.title.capitalizeFirst(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: todo.isCompleted
                            ? AppTypography.h4.copyWith(
                                decoration: TextDecoration.lineThrough,
                                color: AppColors.getTextColor(context)
                                    .withValues(alpha: .4),
                              )
                            : AppTypography.h4.copyWith(
                                color: AppColors.getTextColor(context),
                              ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: categoryColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  CategoryUtils.getIcon(todo.category),
                                  size: 10,
                                  color: categoryColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  todo.category,
                                  style: AppTypography.caption.copyWith(
                                    color: categoryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (dueLabel.isNotEmpty) ...[
                            8.kW,
                            Expanded(
                              child: Text(
                                dueLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: todo.isCompleted
                                    ? AppTypography.bodySm.copyWith(
                                        decoration: TextDecoration.lineThrough,
                                        color: AppColors.getTextColor(context)
                                            .withValues(alpha: .3),
                                      )
                                    : AppTypography.bodySm.copyWith(
                                        color: isOverdue
                                            ? AppColors.error
                                            : AppColors.getTextColor(context)
                                                .withValues(alpha: .5),
                                        fontWeight: isOverdue
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (!todo.isCompleted && onStartFocus != null)
                IconButton(
                  onPressed: onStartFocus,
                  tooltip: 'Focus on this task',
                  icon: Icon(
                    Icons.play_circle_outline_rounded,
                    size: 24,
                    color: AppColors.getAccent(context),
                  ),
                ),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 2),
                height: 48,
                width: 6,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(100),
                    bottomRight: Radius.circular(100),
                  ),
                  color: isOverdue ? AppColors.error : categoryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _dueLabel(BuildContext context, DateTime dueAt) {
    final localizations = MaterialLocalizations.of(context);
    final timeStr = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(dueAt),
      alwaysUse24HourFormat: MediaQuery.of(context).alwaysUse24HourFormat,
    );

    if (!todo.isCompleted) {
      final now = DateTime.now();
      if (dueAt.isBefore(now)) return 'Overdue · $timeStr';

      final today = DateTime(now.year, now.month, now.day);
      final tomorrow = today.add(const Duration(days: 1));
      final dueDay = DateTime(dueAt.year, dueAt.month, dueAt.day);

      if (dueDay == today) return 'Today · $timeStr';
      if (dueDay == tomorrow) return 'Tomorrow · $timeStr';
    }

    return '${localizations.formatShortDate(dueAt)} · $timeStr';
  }
}