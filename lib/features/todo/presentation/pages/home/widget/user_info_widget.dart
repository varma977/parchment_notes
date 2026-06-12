import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskee/app/theme/app_assets.dart';
import 'package:taskee/app/theme/app_colors.dart';
import 'package:taskee/app/theme/app_typography.dart';
import 'package:taskee/di/dependency_injection.dart';
import 'package:taskee/features/focus/data/focus_stats_service.dart';
import 'package:taskee/features/shared/cubit/theme_cubit.dart';
import 'package:taskee/features/shared/widgets/app_icon_switcher.dart';
import 'package:taskee/features/todo/presentation/bloc/todo_bloc.dart';
import 'package:taskee/features/todo/presentation/bloc/todo_state.dart';

class UserInfoWidget extends StatefulWidget {
  final VoidCallback onSearchTap;
  final bool searchVisible;

  const UserInfoWidget({
    super.key,
    required this.onSearchTap,
    required this.searchVisible,
  });

  @override
  State<UserInfoWidget> createState() => _UserInfoWidgetState();
}

class _UserInfoWidgetState extends State<UserInfoWidget> {
  String _userName = 'Guest';

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('user_profile_name') ?? 'Guest';
    });
  }

  Future<void> _saveUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_profile_name', name);
    setState(() {
      _userName = name.isNotEmpty ? name : 'Guest';
    });
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return 'GOOD MORNING';
    } else if (hour >= 12 && hour < 17) {
      return 'GOOD AFTERNOON';
    } else if (hour >= 17 && hour < 21) {
      return 'GOOD EVENING';
    } else {
      return 'HELLO';
    }
  }

  void _showEditNameDialog() {
    final controller = TextEditingController(
      text: _userName == 'Guest' ? '' : _userName,
    );
    showDialog(
      context: context,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? AppColors.surface : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: AppColors.getBorderColor(context)),
          ),
          title: Text(
            'Customize Name',
            style: AppTypography.h3.copyWith(
              color: AppColors.getTextColor(context),
            ),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLength: 18,
            style: TextStyle(color: AppColors.getTextColor(context)),
            decoration: InputDecoration(
              hintText: 'Enter your name...',
              hintStyle: TextStyle(
                color: isDark ? Colors.white30 : Colors.black38,
              ),
              counterStyle: TextStyle(
                color: isDark ? Colors.white30 : Colors.black38,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                _saveUserName(controller.text.trim());
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeCubit>().state;
    final isDark = themeMode == ThemeMode.dark;
    final accent = isDark ? AppColors.accent : AppColors.accentLight;
    final surfaceVar = isDark
        ? AppColors.surfaceVariant
        : AppColors.surfaceVariantLight;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getGreeting(),
                      style: AppTypography.h2.copyWith(
                        color: AppColors.getTextColor(context),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Here is your plan\nfor today, $_userName',
                      style: AppTypography.bodyMd.copyWith(
                        color: isDark ? Colors.white54 : Colors.black54,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              _HeaderIconButton(
                icon: widget.searchVisible
                    ? Icons.close_rounded
                    : Icons.search_rounded,
                color: widget.searchVisible ? accent : null,
                background: surfaceVar,
                onTap: widget.onSearchTap,
              ),
              const SizedBox(width: 8),
              _HeaderIconButton(
                icon: Icons.tune_rounded,
                background: surfaceVar,
                onTap: () => showAppSettingsSheet(context),
              ),
              const SizedBox(width: 8),
              _HeaderIconButton(
                icon: isDark
                    ? Icons.wb_sunny_rounded
                    : Icons.mode_night_rounded,
                background: surfaceVar,
                onTap: () => context.read<ThemeCubit>().toggleTheme(),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: _showEditNameDialog,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: accent.withValues(alpha: 0.5),
                      width: 2,
                    ),
                  ),
                  child: const CircleAvatar(
                    radius: 22,
                    backgroundImage: AssetImage(AppAssets.profileImg),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _WellbeingRow(isDark: isDark, accent: accent),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final Color background;
  final Color? color;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.background,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: Icon(
          icon,
          size: 18,
          color: color ?? AppColors.getAccent(context),
        ),
      ),
    );
  }
}

/// Today's focus minutes, streak and completed-task count at a glance.
class _WellbeingRow extends StatelessWidget {
  final bool isDark;
  final Color accent;

  const _WellbeingRow({required this.isDark, required this.accent});

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.getTextColor(context).withValues(alpha: 0.65);
    return FutureBuilder<FocusStats>(
      future: getIt<FocusStatsService>().getTodayStats(),
      builder: (context, snapshot) {
        final stats = snapshot.data;
        return Row(
          children: [
            _StatItem(
              icon: Icons.timer_outlined,
              iconColor: accent,
              label: '${stats?.minutesToday ?? 0}m focus',
              labelColor: muted,
            ),
            const SizedBox(width: 16),
            _StatItem(
              icon: Icons.local_fire_department_rounded,
              iconColor: const Color(0xFFFF8A50),
              label: '${stats?.streak ?? 0} day streak',
              labelColor: muted,
            ),
            const SizedBox(width: 16),
            BlocBuilder<TodoBloc, TodoState>(
              builder: (context, state) {
                final done = state is TodoLoadedState
                    ? state.todoModel.todoList
                        .where((t) => t.isCompleted)
                        .length
                    : 0;
                return _StatItem(
                  icon: Icons.check_circle_outline_rounded,
                  iconColor: AppColors.success,
                  label: '$done done',
                  labelColor: muted,
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final Color labelColor;

  const _StatItem({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: iconColor),
        const SizedBox(width: 5),
        Text(
          label,
          style: AppTypography.labelMd.copyWith(
            color: labelColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
