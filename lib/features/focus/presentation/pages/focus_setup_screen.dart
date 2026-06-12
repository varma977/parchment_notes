import 'package:flutter/material.dart';

import 'package:taskee/app/extension/context_extension.dart';
import 'package:taskee/app/theme/app_colors.dart';
import 'package:taskee/app/theme/app_typography.dart';
import 'package:taskee/di/dependency_injection.dart';
import 'package:taskee/features/focus/data/focus_stats_service.dart';
import 'package:taskee/features/focus/presentation/cubit/focus_cubit.dart';
import 'package:taskee/features/focus/presentation/pages/focus_screen.dart';

/// Landing page for focus mode — pick a duration, see weekly progress
/// and the running pomodoro challenge.
class FocusSetupScreen extends StatefulWidget {
  const FocusSetupScreen({super.key});

  @override
  State<FocusSetupScreen> createState() => _FocusSetupScreenState();
}

class _FocusSetupScreenState extends State<FocusSetupScreen> {
  late Future<List<DayFocus>> _weekFuture;

  @override
  void initState() {
    super.initState();
    _weekFuture = getIt<FocusStatsService>().getWeekStats();
  }

  void _refreshStats() {
    setState(() {
      _weekFuture = getIt<FocusStatsService>().getWeekStats();
    });
  }

  Future<void> _openTimer(int minutes) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FocusScreen(initialMinutes: minutes),
      ),
    );
    _refreshStats();
  }

  void _askCustomDuration() {
    final controller = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: isDark ? AppColors.surface : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.getBorderColor(context)),
        ),
        title: Text(
          'Custom duration',
          style: AppTypography.h3.copyWith(
            color: AppColors.getTextColor(context),
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          maxLength: 3,
          style: TextStyle(color: AppColors.getTextColor(context)),
          decoration: InputDecoration(
            hintText: 'Minutes (1-180)',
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
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              final minutes = int.tryParse(controller.text.trim());
              Navigator.pop(dialogContext);
              if (minutes != null && minutes >= 1 && minutes <= 180) {
                _openTimer(minutes);
              }
            },
            child: const Text('Start'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    'TRACK YOUR\nFOCUS TIME',
                    style: AppTypography.displayMd.copyWith(
                      color: AppColors.getTextColor(context),
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.getSurfaceVariant(context),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: AppColors.getTextColor(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _DurationGrid(
              onPick: _openTimer,
              onCustom: _askCustomDuration,
            ),
            const SizedBox(height: 24),
            FutureBuilder<List<DayFocus>>(
              future: _weekFuture,
              builder: (context, snapshot) {
                final week = snapshot.data ?? const <DayFocus>[];
                final sessionsThisWeek =
                    week.fold(0, (sum, d) => sum + d.sessions);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ChallengeCard(sessionsThisWeek: sessionsThisWeek),
                    const SizedBox(height: 24),
                    Text(
                      'This week progress',
                      style: AppTypography.h4.copyWith(
                        color: AppColors.getTextColor(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _WeekChart(week: week),
                  ],
                );
              },
            ),
            SizedBox(height: context.screenHeight * 0.04),
          ],
        ),
      ),
    );
  }
}

class _DurationGrid extends StatelessWidget {
  final ValueChanged<int> onPick;
  final VoidCallback onCustom;

  const _DurationGrid({required this.onPick, required this.onCustom});

  @override
  Widget build(BuildContext context) {
    final options = FocusCubit.durationOptions;
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.7,
      children: [
        ...options.map(
          (minutes) => _DurationCard(
            onTap: () => onPick(minutes),
            highlight: minutes == FocusCubit.defaultFocusMinutes,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$minutes',
                  style: AppTypography.displayMd.copyWith(
                    color: AppColors.getTextColor(context),
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
                Text(
                  'min',
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.getTextColor(context)
                        .withValues(alpha: 0.45),
                  ),
                ),
              ],
            ),
          ),
        ),
        _DurationCard(
          onTap: onCustom,
          highlight: false,
          child: Icon(
            Icons.add_rounded,
            size: 34,
            color: AppColors.getTextColor(context).withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}

class _DurationCard extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final bool highlight;

  const _DurationCard({
    required this.child,
    required this.onTap,
    required this.highlight,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.getAccent(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: highlight
              ? accent.withValues(alpha: 0.12)
              : AppColors.getSurfaceVariant(context).withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: highlight
                ? accent.withValues(alpha: 0.5)
                : AppColors.getBorderColor(context),
          ),
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  final int sessionsThisWeek;

  const _ChallengeCard({required this.sessionsThisWeek});

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.getAccent(context);
    final progress =
        (sessionsThisWeek / FocusCubit.weeklyChallengeGoal).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.getGreyCard(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.getBorderColor(context)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pomodoro challenge',
                  style: AppTypography.h4.copyWith(
                    color: AppColors.getTextColor(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$sessionsThisWeek/${FocusCubit.weeklyChallengeGoal}',
                      style: AppTypography.displayMd.copyWith(
                        color: AppColors.getTextColor(context),
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        'sessions this week',
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.getTextColor(context)
                              .withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) =>
                        LinearProgressIndicator(
                      value: value,
                      minHeight: 8,
                      backgroundColor: AppColors.getSurfaceVariant(context),
                      valueColor: AlwaysStoppedAnimation(accent),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => SizedBox(
              width: 58,
              height: 58,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: value,
                    strokeWidth: 5,
                    strokeCap: StrokeCap.round,
                    backgroundColor: AppColors.getSurfaceVariant(context),
                    valueColor: AlwaysStoppedAnimation(accent),
                  ),
                  Text(
                    '${(value * 100).round()}%',
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.getTextColor(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  final List<DayFocus> week;

  const _WeekChart({required this.week});

  static const _dayLetters = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.getAccent(context);
    final maxMinutes = week.isEmpty
        ? 0
        : week.map((d) => d.minutes).reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.getGreyCard(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.getBorderColor(context)),
      ),
      child: SizedBox(
        height: 150,
        child: week.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: week.map((day) {
                  final isToday = day.day.day == DateTime.now().day &&
                      day.day.month == DateTime.now().month;
                  final fraction =
                      maxMinutes == 0 ? 0.0 : day.minutes / maxMinutes;
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (day.minutes > 0)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              '${day.minutes}m',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.getTextColor(context)
                                    .withValues(alpha: 0.55),
                              ),
                            ),
                          ),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: fraction),
                          duration: const Duration(milliseconds: 700),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) => Container(
                            width: 14,
                            height: 8 + 86 * value,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(99),
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: isToday
                                    ? [accent, const Color(0xFFFF6B8A)]
                                    : [
                                        accent.withValues(alpha: 0.55),
                                        accent.withValues(alpha: 0.85),
                                      ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _dayLetters[day.day.weekday - 1],
                          style: AppTypography.labelSm.copyWith(
                            color: isToday
                                ? accent
                                : AppColors.getTextColor(context)
                                    .withValues(alpha: 0.45),
                            fontWeight:
                                isToday ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
      ),
    );
  }
}
