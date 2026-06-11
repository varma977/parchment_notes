import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:taskee/app/extension/context_extension.dart';
import 'package:taskee/app/extension/widget_padding_extension.dart';
import 'package:taskee/app/theme/app_colors.dart';
import 'package:taskee/app/theme/app_typography.dart';
import 'package:taskee/app/helper/category_utils.dart';
import 'package:taskee/features/shared/cubit/permission_cubit.dart';
import 'package:taskee/features/shared/cubit/tab_cubit.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) => _handleShortcut());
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

  Widget _buildTabAndSearchRow() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Expanded(child: _buildTabBar(_tabController)),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => setState(() {
            _searchVisible = !_searchVisible;
            if (!_searchVisible) _searchQuery = '';
          }),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _searchVisible
                  ? (isDark ? AppColors.accent : AppColors.accentLight)
                  : AppColors.getSurfaceVariant(context),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              _searchVisible ? Icons.close_rounded : Icons.search_rounded,
              size: 18,
              color: _searchVisible
                  ? (isDark ? AppColors.background : Colors.white)
                  : AppColors.getTextColor(context),
            ),
          ),
        ),
      ],
    ).paddingSymmetric(horizontal: 20);
  }

  Widget _buildTabBar(TabController controller) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.getSurfaceVariant(context),
        borderRadius: BorderRadius.circular(30),
      ),
      child: IntrinsicWidth(
        child: TabBar(
          controller: controller,
          indicator: BoxDecoration(
            color: isDark ? AppColors.accentMuted : AppColors.accentMutedLight,
            borderRadius: BorderRadius.circular(30),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          labelStyle: AppTypography.labelLg.copyWith(
            fontSize: 13.5,
            fontWeight: FontWeight.bold,
          ),
          labelColor: AppColors.getTextColor(context),
          unselectedLabelColor: isDark ? Colors.white38 : Colors.black38,
          tabs: [
            Tab(text: 'TASKS').paddingSymmetric(horizontal: 14),
            Tab(text: 'NOTES').paddingSymmetric(horizontal: 14),
          ],
        ),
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlocListener<TabCubit, int>(
      listener: (context, tabIndex) {
        if (_tabController.index != tabIndex) {
          _tabController.animateTo(tabIndex, duration: Duration.zero);
        }
      },
      child: Scaffold(
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.gotTo(const CreateTaskOrNoteScreen()),
          backgroundColor: isDark ? AppColors.accent : AppColors.accentLight,
          foregroundColor: isDark ? AppColors.background : Colors.white,
          child: const Icon(Icons.add),
        ),
        body: AppGradient(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const UserInfoWidget(),
              BlocBuilder<PermissionCubit, PermissionState>(
                builder: (context, permissions) =>
                    _buildPermissionBanner(permissions),
              ),
              const SizedBox(height: 8),
              _buildCategoryFilterBar(),
              const SizedBox(height: 12),
              _buildTabAndSearchRow(),
              if (_searchVisible) _buildSearchBar(),
              const SizedBox(height: 8),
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
            ],
          ),
        ),
      ),
    );
  }
}
