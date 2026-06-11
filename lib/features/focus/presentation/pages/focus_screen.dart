import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:taskee/app/theme/app_colors.dart';
import 'package:taskee/app/theme/app_typography.dart';
import 'package:taskee/di/dependency_injection.dart';
import 'package:taskee/features/focus/presentation/cubit/focus_cubit.dart';

/// Immersive Pomodoro screen — breathing aurora background, glowing
/// progress ring, session dots and daily focus stats.
class FocusScreen extends StatelessWidget {
  final String? taskTitle;

  const FocusScreen({super.key, this.taskTitle});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<FocusCubit>(),
      child: _FocusView(taskTitle: taskTitle),
    );
  }
}

class _FocusView extends StatefulWidget {
  final String? taskTitle;

  const _FocusView({this.taskTitle});

  @override
  State<_FocusView> createState() => _FocusViewState();
}

class _FocusViewState extends State<_FocusView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath;

  @override
  void initState() {
    super.initState();
    _breath = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  Color _phaseColor(BuildContext context, FocusPhase phase) {
    switch (phase) {
      case FocusPhase.focus:
        return AppColors.getAccent(context);
      case FocusPhase.shortBreak:
        return AppColors.success;
      case FocusPhase.longBreak:
        return AppColors.warning;
    }
  }

  String _phaseLabel(FocusPhase phase) {
    switch (phase) {
      case FocusPhase.focus:
        return 'DEEP FOCUS';
      case FocusPhase.shortBreak:
        return 'SHORT BREAK';
      case FocusPhase.longBreak:
        return 'LONG BREAK';
    }
  }

  IconData _phaseIcon(FocusPhase phase) {
    switch (phase) {
      case FocusPhase.focus:
        return Icons.bolt_rounded;
      case FocusPhase.shortBreak:
        return Icons.coffee_rounded;
      case FocusPhase.longBreak:
        return Icons.spa_rounded;
    }
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FocusCubit, FocusState>(
      listenWhen: (prev, curr) => prev.phase != curr.phase,
      listener: (context, state) => HapticFeedback.mediumImpact(),
      builder: (context, state) {
        final cubit = context.read<FocusCubit>();
        final color = _phaseColor(context, state.phase);
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: _BreathingBackground(animation: _breath, color: color),
              ),
              SafeArea(
                child: Column(
                  children: [
                    _buildTopBar(context),
                    const Spacer(),
                    _buildPhaseChip(state, color),
                    const SizedBox(height: 28),
                    _buildRing(state, color),
                    const SizedBox(height: 28),
                    _SessionDots(
                      completedSessions: state.completedSessions,
                      color: color,
                    ),
                    const SizedBox(height: 20),
                    _buildDurationChips(state, color, cubit),
                    const Spacer(),
                    _buildControls(state, color, isDark, cubit),
                    const SizedBox(height: 28),
                    _buildStatsFooter(state),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.getSurfaceVariant(context),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.close_rounded,
                size: 18,
                color: AppColors.getTextColor(context),
              ),
            ),
          ),
          Expanded(
            child: widget.taskTitle == null
                ? const SizedBox.shrink()
                : Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.getSurfaceVariant(context),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.getBorderColor(context),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.push_pin_rounded,
                            size: 13,
                            color: AppColors.getAccent(context),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              widget.taskTitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelMd.copyWith(
                                color: AppColors.getTextColor(context),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
          // Mirrors the close button so the title chip stays centered.
          const SizedBox(width: 38),
        ],
      ),
    );
  }

  Widget _buildPhaseChip(FocusState state, Color color) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_phaseIcon(state.phase), size: 15, color: color),
          const SizedBox(width: 6),
          Text(
            _phaseLabel(state.phase),
            style: AppTypography.labelMd.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRing(FocusState state, Color color) {
    return AnimatedBuilder(
      animation: _breath,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_breath.value);
        final scale = state.isRunning ? 1 + 0.02 * t : 1.0;
        return Transform.scale(scale: scale, child: child);
      },
      child: SizedBox(
        width: 268,
        height: 268,
        child: CustomPaint(
          painter: _FocusRingPainter(
            progress: state.progress,
            color: color,
            trackColor: AppColors.getSurfaceVariant(context),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(state.remainingSeconds),
                  style: AppTypography.displayLg.copyWith(
                    fontSize: 58,
                    color: AppColors.getTextColor(context),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  state.status == FocusStatus.running
                      ? 'stay in the zone'
                      : state.status == FocusStatus.paused
                          ? 'paused'
                          : 'ready when you are',
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.getTextColor(context)
                        .withValues(alpha: 0.45),
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDurationChips(
    FocusState state,
    Color color,
    FocusCubit cubit,
  ) {
    final visible =
        state.status == FocusStatus.idle && state.phase == FocusPhase.focus;
    return SizedBox(
      height: 36,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: visible ? 1 : 0,
        child: IgnorePointer(
          ignoring: !visible,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: FocusCubit.durationOptions.map((minutes) {
              final selected = state.focusMinutes == minutes;
              return GestureDetector(
                onTap: () => cubit.selectDuration(minutes),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? color.withValues(alpha: 0.18)
                        : AppColors.getSurfaceVariant(context),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selected
                          ? color.withValues(alpha: 0.6)
                          : Colors.transparent,
                    ),
                  ),
                  child: Text(
                    '$minutes min',
                    style: AppTypography.labelMd.copyWith(
                      color: selected
                          ? color
                          : AppColors.getTextColor(context)
                              .withValues(alpha: 0.6),
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildControls(
    FocusState state,
    Color color,
    bool isDark,
    FocusCubit cubit,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _RoundIconButton(
          icon: Icons.refresh_rounded,
          onTap: cubit.reset,
        ),
        const SizedBox(width: 28),
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            state.isRunning ? cubit.pause() : cubit.start();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color, color.withValues(alpha: 0.75)],
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: state.isRunning ? 0.5 : 0.3),
                  blurRadius: state.isRunning ? 30 : 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              state.isRunning
                  ? Icons.pause_rounded
                  : Icons.play_arrow_rounded,
              size: 38,
              color: isDark ? AppColors.background : Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 28),
        _RoundIconButton(
          icon: Icons.skip_next_rounded,
          onTap: cubit.skip,
        ),
      ],
    );
  }

  Widget _buildStatsFooter(FocusState state) {
    final textColor = AppColors.getTextColor(context).withValues(alpha: 0.65);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.getSurfaceVariant(context).withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.getBorderColor(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_outlined, size: 14, color: textColor),
          const SizedBox(width: 5),
          Text(
            '${state.minutesToday}m today',
            style: AppTypography.labelMd.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          _dotSeparator(textColor),
          const Icon(
            Icons.local_fire_department_rounded,
            size: 14,
            color: Color(0xFFFF8A50),
          ),
          const SizedBox(width: 5),
          Text(
            '${state.streak} day streak',
            style: AppTypography.labelMd.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _dotSeparator(Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Container(
        width: 3,
        height: 3,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.getSurfaceVariant(context),
          border: Border.all(color: AppColors.getBorderColor(context)),
        ),
        child: Icon(
          icon,
          size: 24,
          color: AppColors.getTextColor(context).withValues(alpha: 0.7),
        ),
      ),
    );
  }
}

class _SessionDots extends StatelessWidget {
  final int completedSessions;
  final Color color;

  const _SessionDots({required this.completedSessions, required this.color});

  @override
  Widget build(BuildContext context) {
    final filled = completedSessions == 0
        ? 0
        : completedSessions % FocusCubit.sessionsPerCycle == 0
            ? FocusCubit.sessionsPerCycle
            : completedSessions % FocusCubit.sessionsPerCycle;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(FocusCubit.sessionsPerCycle, (index) {
        final isFilled = index < filled;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 5),
          width: isFilled ? 22 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isFilled
                ? color
                : AppColors.getTextColor(context).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(99),
          ),
        );
      }),
    );
  }
}

/// Aurora orbs that slowly drift and breathe behind the timer.
class _BreathingBackground extends StatelessWidget {
  final Animation<double> animation;
  final Color color;

  const _BreathingBackground({required this.animation, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(animation.value);
        return Stack(
          children: [
            Positioned(
              top: -120 + 30 * t,
              left: -90,
              child: _orb(300 + 40 * t, 0.20),
            ),
            Positioned(
              bottom: -100 - 25 * t,
              right: -110,
              child: _orb(340 - 40 * t, 0.14),
            ),
            Positioned(
              top: 260 - 20 * t,
              right: -140,
              child: _orb(220 + 30 * t, 0.08),
            ),
          ],
        );
      },
    );
  }

  Widget _orb(double size, double alpha) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}

/// Track + glowing gradient arc + end knob.
class _FocusRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;

  _FocusRingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 14;
    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..color = trackColor;
    canvas.drawCircle(center, radius, trackPaint);

    // Minute ticks on the track.
    final tickPaint = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = trackColor.withValues(alpha: 0.9);
    for (int i = 0; i < 12; i++) {
      final angle = i * math.pi / 6;
      final outer = center +
          Offset(math.cos(angle), math.sin(angle)) * (radius - 16);
      final inner = center +
          Offset(math.cos(angle), math.sin(angle)) * (radius - 22);
      canvas.drawLine(inner, outer, tickPaint);
    }

    if (sweepAngle <= 0) return;

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawArc(rect, startAngle, sweepAngle, false, glowPaint);

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: 2 * math.pi,
        transform: const GradientRotation(startAngle),
        colors: [color.withValues(alpha: 0.35), color],
        stops: const [0.0, 1.0],
      ).createShader(rect);
    canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);

    // Knob at the head of the arc.
    final knobAngle = startAngle + sweepAngle;
    final knobCenter = center +
        Offset(math.cos(knobAngle), math.sin(knobAngle)) * radius;
    canvas.drawCircle(
      knobCenter,
      9,
      Paint()
        ..color = color.withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(knobCenter, 7, Paint()..color = color);
    canvas.drawCircle(knobCenter, 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_FocusRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor;
}
