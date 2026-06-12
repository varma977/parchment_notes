import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A running focus/break phase persisted by wall-clock end time, so the
/// countdown survives app restarts (including the task restart Android
/// forces when the launcher icon alias changes).
class ActiveFocusSession {
  final int endsAtMillis;
  final int totalSeconds;
  final int focusMinutes;
  final String phase; // FocusPhase.name
  final int completedSessions;
  final String? taskTitle;

  const ActiveFocusSession({
    required this.endsAtMillis,
    required this.totalSeconds,
    required this.focusMinutes,
    required this.phase,
    required this.completedSessions,
    this.taskTitle,
  });

  int get remainingSeconds =>
      ((endsAtMillis - DateTime.now().millisecondsSinceEpoch) / 1000).round();

  bool get isStillRunning => remainingSeconds > 1;

  Map<String, dynamic> toJson() => {
        'endsAtMillis': endsAtMillis,
        'totalSeconds': totalSeconds,
        'focusMinutes': focusMinutes,
        'phase': phase,
        'completedSessions': completedSessions,
        'taskTitle': taskTitle,
      };

  static ActiveFocusSession? fromJson(Map<String, dynamic> json) {
    try {
      return ActiveFocusSession(
        endsAtMillis: json['endsAtMillis'] as int,
        totalSeconds: json['totalSeconds'] as int,
        focusMinutes: json['focusMinutes'] as int,
        phase: json['phase'] as String,
        completedSessions: json['completedSessions'] as int,
        taskTitle: json['taskTitle'] as String?,
      );
    } catch (_) {
      return null;
    }
  }
}

class FocusSessionStore {
  static const _kSession = 'focus_active_session';

  Future<void> save(ActiveFocusSession session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSession, jsonEncode(session.toJson()));
  }

  Future<ActiveFocusSession?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kSession);
    if (raw == null) return null;
    try {
      return ActiveFocusSession.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kSession);
  }
}
