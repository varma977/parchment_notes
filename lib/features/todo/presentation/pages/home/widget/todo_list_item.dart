import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:taskee/app/extension/capital_firstletter_extension.dart';
import 'package:taskee/app/extension/context_extension.dart';
import 'package:taskee/app/extension/size_extension.dart';
import 'package:taskee/app/theme/app_colors.dart';
import 'package:taskee/app/theme/app_typography.dart';
import 'package:taskee/features/todo/domain/entities/todo.dart';

class TodoListItem extends StatelessWidget {
  final Todo todo;
  final VoidCallback onClickItem;
  final VoidCallback onClickDelete;
  final VoidCallback onToggleComplete;

  const TodoListItem({
    required this.todo,
    required this.onClickItem,
    required this.onClickDelete,
    required this.onToggleComplete,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final dueLabel = _dueLabel(context, todo.dueAt);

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
            border: Border.all(color: AppColors.getBorderColor(context)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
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
                              color: _getCategoryColor(todo.category)
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              todo.category,
                              style: AppTypography.caption.copyWith(
                                color: _getCategoryColor(todo.category),
                                fontWeight: FontWeight.w600,
                              ),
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
                                        color: AppColors.getTextColor(context)
                                            .withValues(alpha: .5),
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
              Container(
                margin: const EdgeInsets.symmetric(vertical: 2),
                height: 48,
                width: 6,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(100),
                    bottomRight: Radius.circular(100),
                  ),
                  color: _getCategoryColor(todo.category),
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
    final date = localizations.formatShortDate(dueAt);
    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(dueAt),
      alwaysUse24HourFormat: MediaQuery.of(context).alwaysUse24HourFormat,
    );
    return '$date $time';
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'work':
        return const Color(0xFF42A5F5); // clean blue
      case 'personal':
        return const Color(0xFFFFB74D); // soft orange
      case 'shopping':
        return const Color(0xFFF06292); // soft pink
      case 'ideas':
        return const Color(0xFFBA68C8); // soft purple
      default:
        return const Color(0xFF81C784); // soft green
    }
  }
}
