import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:taskee/app/theme/app_colors.dart';
import 'package:taskee/app/theme/app_typography.dart';
import 'package:taskee/features/focus/data/app_icon_service.dart';

const _iconChannel = MethodChannel('com.localhostsoftwares.notes/icon');

class _IconOption {
  const _IconOption({
    required this.label,
    required this.iconName,
    required this.bgColor,
    required this.fgColor,
  });

  final String label;
  final String? iconName; // null = default
  final Color bgColor;
  final Color fgColor;
}

const _icons = [
  _IconOption(
    label: 'Default',
    iconName: null,
    bgColor: Color(0xFF6C5CE7),
    fgColor: Colors.white,
  ),
  _IconOption(
    label: 'Dark',
    iconName: 'AppIcon-Dark',
    bgColor: Color(0xFF0D0C1A),
    fgColor: Color(0xFFA29BFE),
  ),
  _IconOption(
    label: 'Vibrant',
    iconName: 'AppIcon-Vibrant',
    bgColor: Color(0xFFEEEEFF),
    fgColor: Color(0xFF6C5CE7),
  ),
];

class AppIconSwitcher extends StatefulWidget {
  const AppIconSwitcher({super.key});

  @override
  State<AppIconSwitcher> createState() => _AppIconSwitcherState();
}

class _AppIconSwitcherState extends State<AppIconSwitcher> {
  String? _currentIconName;
  bool _supported = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final supported =
          await _iconChannel.invokeMethod<bool>('supportsIcons') ?? false;
      final current = supported
          ? await _iconChannel.invokeMethod<String?>('getIcon')
          : null;
      if (mounted) {
        setState(() {
          _supported = supported;
          _currentIconName = current;
        });
      }
    } catch (_) {}
  }

  Future<void> _setIcon(_IconOption opt) async {
    if (!_supported) return;
    try {
      await _iconChannel.invokeMethod('setIcon', opt.iconName);
      await AppIconService.saveUserIcon(opt.iconName);
      if (mounted) setState(() => _currentIconName = opt.iconName);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!_supported) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'Dynamic icons not supported on this device.',
          style: AppTypography.bodySm.copyWith(
            color: AppColors.getTextColor(context).withValues(alpha: 0.5),
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'App Icon',
          style: AppTypography.labelLg.copyWith(
            color: AppColors.getTextColor(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: _icons.map((opt) {
            final isSelected = _currentIconName == opt.iconName;
            return Padding(
              padding: const EdgeInsets.only(right: 16),
              child: GestureDetector(
                onTap: () => _setIcon(opt),
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: opt.bgColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? (isDark
                                    ? AppColors.accent
                                    : AppColors.accentLight)
                              : Colors.transparent,
                          width: 2.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: opt.bgColor.withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          'T',
                          style: TextStyle(
                            color: opt.fgColor,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      opt.label,
                      style: AppTypography.caption.copyWith(
                        color: isSelected
                            ? AppColors.getTextColor(context)
                            : AppColors.getTextColor(context)
                                .withValues(alpha: 0.5),
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

void showAppSettingsSheet(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  showModalBottomSheet(
    context: context,
    backgroundColor:
        isDark ? AppColors.surface : AppColors.backgroundLight,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.black12,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Settings',
            style: AppTypography.h2.copyWith(
              color: AppColors.getTextColor(context),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 24),
          const AppIconSwitcher(),
        ],
      ),
    ),
  );
}
