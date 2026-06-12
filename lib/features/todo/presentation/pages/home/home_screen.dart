import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:taskee/app/extension/capital_firstletter_extension.dart';
import 'package:taskee/app/extension/context_extension.dart';
import 'package:taskee/app/theme/app_colors.dart';
import 'package:taskee/app/theme/app_typography.dart';
import 'package:taskee/app/helper/category_utils.dart';
import 'package:taskee/di/dependency_injection.dart';
import 'package:taskee/features/focus/data/focus_session_store.dart';
import 'package:taskee/features/focus/presentation/pages/focus_screen.dart';
import 'package:taskee/features/focus/presentation/pages/focus_setup_screen.dart';
import 'package:taskee/features/shared/cubit/permission_cubit.dart';
import 'package:taskee/features/shared/cubit/tab_cubit.dart';
import 'package:taskee/features/todo/domain/entities/todo.dart';
import 'package:taskee/features/todo/presentation/bloc/todo_bloc.dart';
import 'package:taskee/features/todo/presentation/bloc/todo_state.dart';
import 'package:taskee/features/todo/presentation/pages/add/create_taskOrNote_screen.dart';
import 'package:taskee/main.dart' show pendingShortcutAction;
import 'package:taskee/features/note/presentation/pages/addNote/widget/note_widget.dart';
import 'package:taskee/features/todo/presentation/pages/home/widget/task_widget.dart';
import 'package:taskee/features/todo/presentation/pages/home/widget/user_info_widget.dart';
import 'package:taskee/features/widget/app_gradient.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late TabController _tabController;
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _searchVisible = false;

  final List<String> _categories = [
    'All',
    'Work',
    'Personal',
    'Shopping',
    'Ideas',
    'Others',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    context.read<PermissionCubit>().checkPermissions();
    pendingShortcutAction.addListener(_handleShortcut);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleShortcut();
      _resumeActiveFocusSession();
    });
    final currentTab = context.read<TabCubit>().state;

    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: currentTab,
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        context.read<TabCubit>().changeTab(_tabController.index);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    pendingShortcutAction.removeListener(_handleShortcut);
    _tabController.dispose();
    super.dispose();
  }

  void _handleShortcut() {
    final action = pendingShortcutAction.value;
    if (action == null || !mounted) return;
    pendingShortcutAction.value = null;
    if (action == 'create_task') {
      context.read<TabCubit>().changeTab(0);
      context.gotTo(const CreateTaskOrNoteScreen());
    } else if (action == 'create_note') {
      context.read<TabCubit>().changeTab(1);
      context.gotTo(const CreateTaskOrNoteScreen());
    }
  }

  /// A focus session keeps counting by wall clock across app restarts —
  /// reopen the timer so the user lands back in it.
  Future<void> _resumeActiveFocusSession() async {
    final session = await getIt<FocusSessionStore>().load();
    if (session == null || !session.isStillRunning || !mounted) return;
    context.gotTo(FocusScreen(
      taskTitle: session.taskTitle,
      initialMinutes: session.focusMinutes,
    ));
  }

  void _toggleSearch() {
    setState(() {
      _searchVisible = !_searchVisible;
      if (!_searchVisible) _searchQuery = '';
    });
  }

  Widget _buildCategoryFilterBar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category;
          return Padding(
            padding: const EdgeInsets.only(right: 5),
            child: ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CategoryUtils.getIcon(category),
                    size: 13,
                    color: isSelected
                        ? (isDark ? AppColors.background : Colors.white)
                        : AppColors.getTextColor(context)
                            .withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 3),
                  Text(category),
                ],
              ),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) setState(() => _selectedCategory = category);
              },
              showCheckmark: false,
              labelStyle: AppTypography.labelMd.copyWith(
                color: isSelected
                    ? (isDark ? AppColors.background : Colors.white)
                    : AppColors.getTextColor(context),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              selectedColor: isDark ? AppColors.accent : AppColors.accentLight,
              backgroundColor: AppColors.getSurfaceVariant(context),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              side: BorderSide.none,
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: TextField(
        autofocus: true,
        onChanged: (v) => setState(() => _searchQuery = v),
        style: TextStyle(
          color: AppColors.getTextColor(context),
          fontSize: 15,
        ),
        decoration: InputDecoration(
          hintText: 'Search tasks and notes...',
          hintStyle: AppTypography.bodyMd.copyWith(
            color: isDark ? Colors.white38 : Colors.black38,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: isDark ? AppColors.textMuted : AppColors.textMutedLight,
            size: 20,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: isDark
                        ? AppColors.textSecondary
                        : AppColors.textSecondaryLight,
                  ),
                  onPressed: () => setState(() => _searchQuery = ''),
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          filled: true,
          fillColor: AppColors.getSurfaceVariant(context),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: (isDark ? AppColors.accent : AppColors.accentLight)
                  .withValues(alpha: 0.5),
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<PermissionCubit>().checkPermissions();
    }
  }

  Widget _buildPermissionBanner(PermissionState permissions) {
    if (permissions.allGranted) return const SizedBox.shrink();

    final String message = !permissions.notificationsAllowed
        ? 'Notifications are disabled. Tap to enable task reminders.'
        : 'Alarms & Reminders permission is required for exact alerts. Tap to allow.';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          if (!permissions.notificationsAllowed) {
            await context
                .read<PermissionCubit>()
                .requestNotificationPermission();
          } else if (!permissions.exactAlarmsAllowed) {
            await context
                .read<PermissionCubit>()
                .requestExactAlarmPermission();
          }
        },
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.error),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: AppTypography.labelMd.copyWith(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.error),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, int tabIndex) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pillColor = isDark ? AppColors.surface : const Color(0xFF1C1B29);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: pillColor,
              borderRadius: BorderRadius.circular(40),
              border: isDark
                  ? Border.all(color: AppColors.getBorderColor(context))
                  : null,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  label: 'Tasks',
                  active: tabIndex == 0,
                  onTap: () => context.read<TabCubit>().changeTab(0),
                ),
                _NavItem(
                  icon: Icons.sticky_note_2_outlined,
                  label: 'Notes',
                  active: tabIndex == 1,
                  onTap: () => context.read<TabCubit>().changeTab(1),
                ),
                _NavItem(
                  icon: Icons.timer_outlined,
                  label: 'Focus',
                  active: false,
                  onTap: () => context.gotTo(const FocusSetupScreen()),
                ),
              ],
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => context.gotTo(const CreateTaskOrNoteScreen()),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? AppColors.accent : AppColors.accentLight,
                boxShadow: [
                  BoxShadow(
                    color: (isDark ? AppColors.accent : AppColors.accentLight)
                        .withValues(alpha: 0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(
                Icons.add_rounded,
                size: 28,
                color: isDark ? AppColors.background : Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TabCubit, int>(
      listener: (context, tabIndex) {
        if (_tabController.index != tabIndex) {
          _tabController.animateTo(tabIndex, duration: Duration.zero);
        }
      },
      child: Scaffold(
        body: AppGradient(
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UserInfoWidget(
                  onSearchTap: _toggleSearch,
                  searchVisible: _searchVisible,
                ),
                BlocBuilder<PermissionCubit, PermissionState>(
                  builder: (context, permissions) =>
                      _buildPermissionBanner(permissions),
                ),
                const SizedBox(height: 8),
                const _UpNextBanner(),
                const SizedBox(height: 4),
                _buildCategoryFilterBar(),
                if (_searchVisible) _buildSearchBar(),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      TaskWidget(
                        selectedCategory: _selectedCategory,
                        searchQuery: _searchQuery,
                      ),
                      NoteWidget(
                        selectedCategory: _selectedCategory,
                        searchQuery: _searchQuery,
                      ),
                    ],
                  ),
                ),
                BlocBuilder<TabCubit, int>(
                  builder: (context, tabIndex) =>
                      _buildBottomBar(context, tabIndex),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding:
            EdgeInsets.symmetric(horizontal: active ? 16 : 12, vertical: 10),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: active ? const Color(0xFF1C1B29) : Colors.white60,
            ),
            if (active) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTypography.labelLg.copyWith(
                  color: const Color(0xFF1C1B29),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Purple highlight card — pending count and the next task due.
class _UpNextBanner extends StatelessWidget {
  const _UpNextBanner();

  Todo? _nextTask(List<Todo> todos) {
    final pending = todos.where((t) => !t.isCompleted).toList()
      ..sort((a, b) => a.dueAt.compareTo(b.dueAt));
    if (pending.isEmpty) return null;
    // Prefer the first task still ahead of now; otherwise the most overdue.
    final now = DateTime.now();
    return pending.firstWhere(
      (t) => t.dueAt.isAfter(now),
      orElse: () => pending.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlocBuilder<TodoBloc, TodoState>(
      builder: (context, state) {
        if (state is! TodoLoadedState) return const SizedBox.shrink();
        final todos = state.todoModel.todoList;
        final pendingCount = todos.where((t) => !t.isCompleted).length;
        if (pendingCount == 0) return const SizedBox.shrink();

        final next = _nextTask(todos)!;
        final isOverdue = next.dueAt.isBefore(DateTime.now());
        final timeStr = MaterialLocalizations.of(context).formatTimeOfDay(
          TimeOfDay.fromDateTime(next.dueAt),
          alwaysUse24HourFormat: MediaQuery.of(context).alwaysUse24HourFormat,
        );
        final textColor =
            isDark ? AppColors.textPrimary : const Color(0xFF1C1442);

        return GestureDetector(
          onTap: () => context.read<TabCubit>().changeTab(0),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.accentMuted
                  : AppColors.accentMutedLight,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        'YOU HAVE $pendingCount\nPENDING TASK${pendingCount == 1 ? '' : 'S'}',
                        style: AppTypography.h4.copyWith(
                          color: textColor,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_outward_rounded,
                      size: 20,
                      color: textColor,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        next.title.capitalizeFirst(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyLg.copyWith(
                          color: textColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.12)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isOverdue ? 'overdue' : 'next',
                        style: AppTypography.labelSm.copyWith(
                          color: isOverdue ? AppColors.error : textColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  timeStr,
                  style: AppTypography.bodySm.copyWith(
                    color: textColor.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
