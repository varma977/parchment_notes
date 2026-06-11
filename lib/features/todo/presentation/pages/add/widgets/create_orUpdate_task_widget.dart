import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taskee/app/extension/size_extension.dart';
import 'package:taskee/app/extension/widget_padding_extension.dart';
import 'package:taskee/app/theme/app_colors.dart';
import 'package:taskee/app/theme/app_typography.dart';
import 'package:taskee/app/helper/category_utils.dart';
import 'package:taskee/features/todo/presentation/cubit/taskform_cubit.dart';
import 'package:taskee/features/todo/presentation/pages/add/widgets/time_date_picker_widget.dart';
import 'package:taskee/features/widget/app_button.dart';

import '../../../../domain/entities/todo.dart';
import '../../../bloc/todo_bloc.dart';
import '../../../bloc/todo_event.dart';
import '../../../bloc/todo_state.dart';
import 'package:taskee/app/helper/title_field_validator.dart';

class CreateOrUpdateTaskWidget extends StatefulWidget {
  final Todo? todo;

  const CreateOrUpdateTaskWidget({super.key, this.todo});

  @override
  CreateOrUpdateTaskWidgetState createState() =>
      CreateOrUpdateTaskWidgetState();
}

class CreateOrUpdateTaskWidgetState extends State<CreateOrUpdateTaskWidget> {
  late final TextEditingController _titleController;
  final _todoFormKey = GlobalKey<FormState>();
  String _selectedCategory = 'Personal';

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
    _titleController = TextEditingController(text: widget.todo?.title ?? '');
    _selectedCategory = widget.todo?.category ?? 'Personal';
  }

  @override
  void dispose() {
    _titleController.dispose();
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
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CategoryUtils.getIcon(category),
                    size: 13,
                    color: isSelected
                        ? (isDark ? Colors.black : Colors.white)
                        : AppColors.getTextColor(context).withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 5),
                  Text(category),
                ],
              ),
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
                color: isSelected
                    ? (isDark ? Colors.black : Colors.white)
                    : AppColors.getTextColor(context),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              selectedColor:
                  isDark ? AppColors.accent : AppColors.accentLight,
              backgroundColor: AppColors.getSurfaceVariant(context),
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

  @override
  Widget build(BuildContext context) {
    final isUpdating = widget.todo != null;

    return BlocProvider(
      create: (_) => TaskFormCubit(widget.todo?.dueAt),
      child: Builder(
        builder: (context) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BlocBuilder<TodoBloc, TodoState>(
                  builder: (context, state) {
                    return Form(
                      key: _todoFormKey,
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
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted:
                                (_) => FocusManager.instance.primaryFocus
                                    ?.unfocus(),
                            key: const Key('addTodo_title_textFormField'),
                            controller: _titleController,
                            maxLines: 1,
                            validator: todoFieldValidator,
                            style: TextStyle(
                              color: AppColors.getTextColor(context),
                            ),
                            decoration: InputDecoration(
                              hintText: 'Write Task title ...',
                              hintStyle: AppTypography.bodyMd.copyWith(
                                color:
                                    Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? Colors.white38
                                        : Colors.black38,
                              ),
                            ),
                          ),
                          30.kH,
                          _buildCategorySelector(),
                          30.kH,
                          Text(
                            'Time & Date (required)',
                            style: AppTypography.labelLg.copyWith(
                              color: AppColors.getTextColor(context),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          10.kH,
                          BlocBuilder<TaskFormCubit, DateTime?>(
                            builder: (context, dueAt) {
                              return DueAtPicker(
                                dueAt: dueAt,
                                onChanged: (value) {
                                  FocusManager.instance.primaryFocus?.unfocus();
                                  context.read<TaskFormCubit>().updateDueAt(
                                    value,
                                  );
                                },
                              );
                            },
                          ),
                          50.kH,
                          AppButton(
                            text: isUpdating ? 'Update Task' : 'Create Task',
                            onTap: () async {
                              final dueAt = context.read<TaskFormCubit>().state;
                              if (_todoFormKey.currentState!.validate() &&
                                  dueAt != null) {
                                if (isUpdating) {
                                  _updateTodo(context, dueAt);
                                } else {
                                  await _addTodo(context, dueAt);
                                }
                                if (context.mounted) context.pop();
                              } else if (dueAt == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Please select due date and time.',
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                          30.kH,
                        ],
                      ),
                    );
                  },
                ),
              ],
            ).paddingSymmetric(horizontal: 20),
          );
        },
      ),
    );
  }

  Future<void> _addTodo(BuildContext context, DateTime dueAt) async {
    final todo = Todo(
      id: 0,
      title: _titleController.text,
      isCompleted: false,
      dueAt: dueAt,
      category: _selectedCategory,
    );
    context.read<TodoBloc>().add(TodoItemAddedEvent(todo));
  }

  void _updateTodo(BuildContext context, DateTime dueAt) {
    final todo = Todo(
      id: widget.todo!.id,
      title: _titleController.text,
      isCompleted: widget.todo!.isCompleted,
      dueAt: dueAt,
      category: _selectedCategory,
    );
    context.read<TodoBloc>().add(TodoItemUpdatedEvent(todo));
  }
}
