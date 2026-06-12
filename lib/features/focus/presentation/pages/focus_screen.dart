import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:taskee/app/theme/app_colors.dart';
import 'package:taskee/app/theme/app_typography.dart';
import 'package:taskee/di/dependency_injection.dart';
import 'package:taskee/features/focus/presentation/cubit/focus_cubit.dart';

/// Immersive Pomodoro timer — gradient tick ring, rotating encouragement,
/// session dots, ticking sound and daily focus stats.
class FocusScreen extends StatelessWidget {
  final String? taskTitle;
  final int initialMinutes;

  const FocusScreen({
    super.key,
    this.taskTitle,
    this.initialMinutes = FocusCubit.defaultFocusMinutes,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FocusCubit(
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        initialMinutes: initialMinutes,
        taskTitle: taskTitle,
      ),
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

  static const _focusPhrases = [
    'YOU ARE\nDOING\nGREAT',
    'STAY\nWITH\nIT',
    'ONE THING\nAT A\nTIME',
    'DEEP WORK\nDEEP\nCALM',
  ];
  static const _breakPhrases = [
    'BREATHE\nIN AND\nOUT',
    'STRETCH\nA\nLITTLE',
    'REST IS\nPART OF\nWORK',
  ];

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

  String _phrase(FocusState state) {
    final phrases =
        state.phase == FocusPhase.focus ? _focusPhrases : _breakPhrases;
    // Rotate the phrase every 20 seconds of the running phase.
    final elapsed = state.totalSeconds - state.remainingSeconds;
    return phrases[(elapsed ~/ 20) % phrases.length];
  }

  String _subtitle(FocusState state) {
    if (state.status == FocusStatus.paused) return 'paused';
    if (state.status == FocusStatus.idle) return 'ready?';
    return state.phase == FocusPhase.focus ? 'just focus' : 'take a break';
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
                    _buildRingAndPhrase(state, color),
                    const SizedBox(height: 26),
                    _SessionDots(
                      completedSessions: state.completedSessions,
                      color: color,
                    ),
                    const Spacer(),
                    _buildControls(state, color, isDark, cubit),
                    const SizedBox(height: 18),
                    _buildSoundToggle(state, cubit),
                    const SizedBox(height: 16),
                    _buildStatsFooter(state),
                    const SizedBox(height: 16),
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
          Expanded(
            child: widget.taskTitle == null
                ? const SizedBox.shrink()
                : Row(
                    children: [
                      Icon(
                        Icons.push_pin_rounded,
                        size: 14,
                        color: AppColors.getAccent(context),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          widget.taskTitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelLg.copyWith(
                            color: AppColors.getTextColor(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.getGreyCard(context),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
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
    );
  }

  Widget _buildRingAndPhrase(FocusState state, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _breath,
            builder: (context, child) {
              final t = Curves.easeInOut.transform(_breath.value);
              final scale = state.isRunning ? 1 + 0.02 * t : 1.0;
              return Transform.scale(scale: scale, child: child);
            },
            child: SizedBox(
              width: 230,
              height: 230,
              child: CustomPaint(
                painter: _TickRingPainter(
                  progress: state.progress,
                  color: color,
                  mutedColor:
                      AppColors.getTextColor(context).withValues(alpha: 0.12),
                ),
                child: Center(
                  child: Container(
                    width: 158,
                    height: 158,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.getGreyCard(context),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.18),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _formatTime(state.remainingSeconds),
                          style: AppTypography.displayMd.copyWith(
                            fontSize: 38,
                            color: AppColors.getTextColor(context),
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                        Text(
                          _subtitle(state),
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.getTextColor(context)
                                .withValues(alpha: 0.45),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 600),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: Text(
                _phrase(state),
                key: ValueKey(_phrase(state)),
                textAlign: TextAlign.right,
                style: AppTypography.displayMd.copyWith(
                  fontSize: 30,
                  height: 1.1,
                  color: AppColors.getTextColor(context),
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ],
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
        _RoundButton(
          size: 56,
          onTap: cubit.skip,
          child: Text(
            'Skip',
            style: AppTypography.labelMd.copyWith(
              color: AppColors.getTextColor(context).withValues(alpha: 0.7),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 26),
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            state.isRunning ? cubit.pause() : cubit.start();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              border: Border.all(
                color: color.withValues(alpha: 0.25),
                width: 6,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: state.isRunning ? 0.5 : 0.3),
                  blurRadius: state.isRunning ? 28 : 16,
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
        const SizedBox(width: 26),
        _RoundButton(
          size: 56,
          onTap: cubit.reset,
          child: Icon(
            Icons.stop_rounded,
            size: 24,
            color: AppColors.getTextColor(context).withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildSoundToggle(FocusState state, FocusCubit cubit) {
    final color = AppColors.getAccent(context);
    return GestureDetector(
      onTap: cubit.toggleTickSound,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            state.tickMuted
                ? Icons.volume_off_rounded
                : Icons.volume_up_rounded,
            size: 17,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            state.tickMuted ? 'Unmute Ticking' : 'Mute Ticking',
            style: AppTypography.labelMd.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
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

class _RoundButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final double size;

  const _RoundButton({
    required this.child,
    required this.onTap,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.getGreyCard(context),
          border: Border.all(color: AppColors.getBorderColor(context)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(child: child),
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

/// Ring of radial tick marks — elapsed ticks glow with a gradient,
/// remaining ticks stay muted; a knob marks the progress head.
class _TickRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color mutedColor;

  _TickRingPainter({
    required this.progress,
    required this.color,
    required this.mutedColor,
  });

  static const int tickCount = 72;
  static const _gradientEnd = Color(0xFFFF6B8A);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2;
    final clamped = progress.clamp(0.0, 1.0);

    for (int i = 0; i < tickCount; i++) {
      final fraction = i / tickCount;
      final angle = -math.pi / 2 + 2 * math.pi * fraction;
      final isElapsed = fraction < clamped;

      final tickLength = isElapsed ? 14.0 : 9.0;
      final paint = Paint()
        ..strokeWidth = isElapsed ? 3.5 : 2.5
        ..strokeCap = StrokeCap.round
        ..color = isElapsed
            ? Color.lerp(color, _gradientEnd, fraction)!
            : mutedColor;

      final dir = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + dir * (outerRadius - tickLength),
        center + dir * outerRadius,
        paint,
      );
    }

    if (clamped <= 0) return;

    // Knob at the progress head.
    final knobAngle = -math.pi / 2 + 2 * math.pi * clamped;
    final knobColor = Color.lerp(color, _gradientEnd, clamped)!;
    final knobCenter = center +
        Offset(math.cos(knobAngle), math.sin(knobAngle)) *
            (outerRadius - 24);
    canvas.drawCircle(
      knobCenter,
      10,
      Paint()
        ..color = knobColor.withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(knobCenter, 8, Paint()..color = knobColor);
    canvas.drawCircle(knobCenter, 3.2, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_TickRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.mutedColor != mutedColor;
}
