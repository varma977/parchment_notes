import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:taskee/features/focus/data/app_icon_service.dart';
import 'package:taskee/features/focus/data/focus_sound_service.dart';
import 'package:taskee/features/focus/data/focus_stats_service.dart';

enum FocusPhase { focus, shortBreak, longBreak }

enum FocusStatus { idle, running, paused }

class FocusState extends Equatable {
  final FocusPhase phase;
  final FocusStatus status;
  final int remainingSeconds;
  final int totalSeconds;
  final int completedSessions;
  final int focusMinutes;
  final int minutesToday;
  final int streak;
  final bool tickMuted;

  const FocusState({
    required this.phase,
    required this.status,
    required this.remainingSeconds,
    required this.totalSeconds,
    required this.completedSessions,
    required this.focusMinutes,
    required this.minutesToday,
    required this.streak,
    required this.tickMuted,
  });

  double get progress =>
      totalSeconds == 0 ? 0 : 1 - remainingSeconds / totalSeconds;

  bool get isRunning => status == FocusStatus.running;

  FocusState copyWith({
    FocusPhase? phase,
    FocusStatus? status,
    int? remainingSeconds,
    int? totalSeconds,
    int? completedSessions,
    int? focusMinutes,
    int? minutesToday,
    int? streak,
    bool? tickMuted,
  }) {
    return FocusState(
      phase: phase ?? this.phase,
      status: status ?? this.status,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      completedSessions: completedSessions ?? this.completedSessions,
      focusMinutes: focusMinutes ?? this.focusMinutes,
      minutesToday: minutesToday ?? this.minutesToday,
      streak: streak ?? this.streak,
      tickMuted: tickMuted ?? this.tickMuted,
    );
  }

  @override
  List<Object> get props => [
        phase,
        status,
        remainingSeconds,
        totalSeconds,
        completedSessions,
        focusMinutes,
        minutesToday,
        streak,
        tickMuted,
      ];
}

class FocusCubit extends Cubit<FocusState> {
  FocusCubit(
    this._statsService,
    this._soundService,
    this._iconService, {
    int initialMinutes = defaultFocusMinutes,
  }) : super(FocusState(
          phase: FocusPhase.focus,
          status: FocusStatus.idle,
          remainingSeconds: initialMinutes * 60,
          totalSeconds: initialMinutes * 60,
          completedSessions: 0,
          focusMinutes: initialMinutes,
          minutesToday: 0,
          streak: 0,
          tickMuted: true,
        )) {
    _loadStats();
  }

  final FocusStatsService _statsService;
  final FocusSoundService _soundService;
  final AppIconService _iconService;
  Timer? _timer;

  static const int defaultFocusMinutes = 25;
  static const int shortBreakMinutes = 5;
  static const int longBreakMinutes = 15;
  static const int sessionsPerCycle = 4;
  static const List<int> durationOptions = [5, 10, 15, 20, 25, 30, 45];
  static const int weeklyChallengeGoal = 35;

  Future<void> _loadStats() async {
    final stats = await _statsService.getTodayStats();
    emit(state.copyWith(
      minutesToday: stats.minutesToday,
      streak: stats.streak,
    ));
  }

  void selectDuration(int minutes) {
    if (state.status != FocusStatus.idle || state.phase != FocusPhase.focus) {
      return;
    }
    emit(state.copyWith(
      focusMinutes: minutes,
      remainingSeconds: minutes * 60,
      totalSeconds: minutes * 60,
    ));
  }

  void start() {
    if (state.isRunning) return;
    _startTimer();
    _soundService.startTicking();
    if (state.phase == FocusPhase.focus) {
      _iconService.showTimerIcon(state.remainingSeconds);
    }
    emit(state.copyWith(status: FocusStatus.running));
  }

  void pause() {
    _timer?.cancel();
    _soundService.stopTicking();
    emit(state.copyWith(status: FocusStatus.paused));
  }

  void reset() {
    _timer?.cancel();
    _soundService.stopTicking();
    _iconService.clearTimerIcon();
    emit(state.copyWith(
      status: FocusStatus.idle,
      remainingSeconds: state.totalSeconds,
    ));
  }

  void skip() => _completePhase(natural: false);

  void toggleTickSound() {
    final muted = !state.tickMuted;
    _soundService.setTickMuted(muted);
    emit(state.copyWith(tickMuted: muted));
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (state.remainingSeconds <= 1) {
      _completePhase(natural: true);
    } else {
      final remaining = state.remainingSeconds - 1;
      if (state.phase == FocusPhase.focus) {
        // No-op until the minute bucket changes.
        _iconService.showTimerIcon(remaining);
      }
      emit(state.copyWith(remainingSeconds: remaining));
    }
  }

  Future<void> _completePhase({required bool natural}) async {
    _timer?.cancel();
    _iconService.clearTimerIcon();

    if (state.phase == FocusPhase.focus) {
      // Only a fully finished focus session counts toward stats.
      final record = natural;
      final sessions = state.completedSessions + (record ? 1 : 0);
      var minutesToday = state.minutesToday;
      var streak = state.streak;
      if (record) {
        _soundService.playFocusComplete();
        final stats = await _statsService.recordSession(state.focusMinutes);
        minutesToday = stats.minutesToday;
        streak = stats.streak;
      }

      final isLongBreak =
          record && sessions > 0 && sessions % sessionsPerCycle == 0;
      final breakSeconds =
          (isLongBreak ? longBreakMinutes : shortBreakMinutes) * 60;

      if (!natural) _soundService.stopTicking();
      emit(state.copyWith(
        phase: isLongBreak ? FocusPhase.longBreak : FocusPhase.shortBreak,
        status: natural ? FocusStatus.running : FocusStatus.idle,
        completedSessions: sessions,
        remainingSeconds: breakSeconds,
        totalSeconds: breakSeconds,
        minutesToday: minutesToday,
        streak: streak,
      ));
      // A finished focus session rolls straight into its break.
      if (natural) _startTimer();
    } else {
      if (natural) _soundService.playBreakOver();
      _soundService.stopTicking();
      final focusSeconds = state.focusMinutes * 60;
      emit(state.copyWith(
        phase: FocusPhase.focus,
        status: FocusStatus.idle,
        remainingSeconds: focusSeconds,
        totalSeconds: focusSeconds,
      ));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    _soundService.stopTicking();
    _iconService.clearTimerIcon();
    return super.close();
  }
}
