import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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

  const FocusState({
    required this.phase,
    required this.status,
    required this.remainingSeconds,
    required this.totalSeconds,
    required this.completedSessions,
    required this.focusMinutes,
    required this.minutesToday,
    required this.streak,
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
      ];
}

class FocusCubit extends Cubit<FocusState> {
  FocusCubit(this._statsService)
      : super(const FocusState(
          phase: FocusPhase.focus,
          status: FocusStatus.idle,
          remainingSeconds: _defaultFocusMinutes * 60,
          totalSeconds: _defaultFocusMinutes * 60,
          completedSessions: 0,
          focusMinutes: _defaultFocusMinutes,
          minutesToday: 0,
          streak: 0,
        )) {
    _loadStats();
  }

  final FocusStatsService _statsService;
  Timer? _timer;

  static const int _defaultFocusMinutes = 25;
  static const int shortBreakMinutes = 5;
  static const int longBreakMinutes = 15;
  static const int sessionsPerCycle = 4;
  static const List<int> durationOptions = [15, 25, 45];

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
    emit(state.copyWith(status: FocusStatus.running));
  }

  void pause() {
    _timer?.cancel();
    emit(state.copyWith(status: FocusStatus.paused));
  }

  void reset() {
    _timer?.cancel();
    emit(state.copyWith(
      status: FocusStatus.idle,
      remainingSeconds: state.totalSeconds,
    ));
  }

  void skip() => _completePhase(natural: false);

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (state.remainingSeconds <= 1) {
      _completePhase(natural: true);
    } else {
      emit(state.copyWith(remainingSeconds: state.remainingSeconds - 1));
    }
  }

  Future<void> _completePhase({required bool natural}) async {
    _timer?.cancel();

    if (state.phase == FocusPhase.focus) {
      // Only a fully finished focus session counts toward stats.
      final record = natural;
      final sessions = state.completedSessions + (record ? 1 : 0);
      var minutesToday = state.minutesToday;
      var streak = state.streak;
      if (record) {
        final stats = await _statsService.recordSession(state.focusMinutes);
        minutesToday = stats.minutesToday;
        streak = stats.streak;
      }

      final isLongBreak =
          record && sessions > 0 && sessions % sessionsPerCycle == 0;
      final breakSeconds =
          (isLongBreak ? longBreakMinutes : shortBreakMinutes) * 60;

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
    return super.close();
  }
}
