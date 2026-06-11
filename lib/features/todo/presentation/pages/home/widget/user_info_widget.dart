import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskee/app/extension/context_extension.dart';
import 'package:taskee/app/extension/size_extension.dart';
import 'package:taskee/features/focus/presentation/pages/focus_screen.dart';
import 'package:taskee/app/theme/app_colors.dart';
import 'package:taskee/app/theme/app_typography.dart';
import 'package:taskee/features/shared/cubit/theme_cubit.dart';
import 'package:taskee/features/shared/widgets/app_icon_switcher.dart';

class UserInfoWidget extends StatefulWidget {
  const UserInfoWidget({super.key});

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
      return 'Good morning';
    } else if (hour >= 12 && hour < 17) {
      return 'Good afternoon';
    } else if (hour >= 17 && hour < 21) {
      return 'Good evening';
    } else {
      return 'Hello';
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
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Plan your Day!',
                style: AppTypography.displayMd.copyWith(
                  color: AppColors.getTextColor(context),
                  fontWeight: FontWeight.w800,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () => context.gotTo(const FocusScreen()),
                    icon: Icon(Icons.timer_rounded, color: accent, size: 22),
                    style: IconButton.styleFrom(
                      backgroundColor: surfaceVar,
                      padding: const EdgeInsets.all(10),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => showAppSettingsSheet(context),
                    icon: Icon(Icons.tune_rounded, color: accent, size: 22),
                    style: IconButton.styleFrom(
                      backgroundColor: surfaceVar,
                      padding: const EdgeInsets.all(10),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => context.read<ThemeCubit>().toggleTheme(),
                    icon: Icon(
                      isDark
                          ? Icons.wb_sunny_rounded
                          : Icons.mode_night_rounded,
                      color: accent,
                      size: 24,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: surfaceVar,
                      padding: const EdgeInsets.all(10),
                    ),
                  ),
                ],
              ),
            ],
          ),
          16.kH,
          GestureDetector(
            onTap: _showEditNameDialog,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getGreeting(),
                      style: AppTypography.bodyMd.copyWith(
                        color: isDark ? Colors.white54 : Colors.black54,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          _userName,
                          style: AppTypography.h1.copyWith(
                            color: AppColors.getTextColor(context),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        8.kW,
                        Icon(
                          Icons.edit_rounded,
                          size: 16,
                          color: isDark ? Colors.white30 : Colors.black38,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
