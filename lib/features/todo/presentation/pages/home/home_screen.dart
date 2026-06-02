import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:taskee/app/extension/context_extension.dart';
import 'package:taskee/app/extension/widget_padding_extension.dart';
import 'package:taskee/app/theme/app_colors.dart';
import 'package:taskee/app/theme/app_typography.dart';
import 'package:taskee/features/shared/cubit/tab_cubit.dart';

import 'package:taskee/features/todo/data/datasource/notification_service.dart';
import 'package:taskee/features/todo/presentation/pages/add/create_taskOrNote_screen.dart';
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
  bool _notificationsAllowed = true;
  bool _exactAlarmsAllowed = true;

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
    _checkPermissions();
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
    _tabController.dispose();
    super.dispose();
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
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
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
            ),
          );
        },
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

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPermissions();
    }
  }

  Future<void> _checkPermissions() async {
    final hasNotif = await NotificationService().hasNotificationPermission();
    final hasExact = await NotificationService().hasExactAlarmPermission();
    if (mounted) {
      setState(() {
        _notificationsAllowed = hasNotif;
        _exactAlarmsAllowed = hasExact;
      });
    }
  }

  Widget _buildPermissionBanner() {
    if (_notificationsAllowed && _exactAlarmsAllowed) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final String message = !_notificationsAllowed
        ? 'Notifications are disabled. Tap to enable task reminders.'
        : 'Alarms & Reminders permission is required for exact alerts. Tap to allow.';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF3E2723) : const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFFD84315) : const Color(0xFFEF9A9A),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: () async {
          if (!_notificationsAllowed) {
            await NotificationService().requestNotificationPermission();
          } else if (!_exactAlarmsAllowed) {
            await NotificationService().requestExactAlarmPermission();
          }
          _checkPermissions();
        },
        child: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: isDark ? const Color(0xFFFF8A65) : const Color(0xFFD32F2F),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: AppTypography.labelMd.copyWith(
                  color: isDark ? const Color(0xFFFFCCBC) : const Color(0xFFC62828),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isDark ? const Color(0xFFFF8A65) : const Color(0xFFD32F2F),
            ),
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
        floatingActionButton: IgnorePointer(
          ignoring: false,
          child: FloatingActionButton(
            onPressed: () => context.gotTo(const CreateTaskOrNoteScreen()),
            backgroundColor:
                isDark ? const Color(0xFFD4E157) : const Color(0xFF6A7712),
            foregroundColor: isDark ? Colors.black : Colors.white,
            child: const Icon(Icons.add),
          ),
        ),
        body: AppGradient(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const UserInfoWidget(),
              _buildPermissionBanner(),
              const SizedBox(height: 8),
              _buildCategoryFilterBar(),
              const SizedBox(height: 12),
              _buildTabBar(_tabController).paddingSymmetric(horizontal: 20),
              const SizedBox(height: 12),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    TaskWidget(selectedCategory: _selectedCategory),
                    NoteWidget(selectedCategory: _selectedCategory),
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
