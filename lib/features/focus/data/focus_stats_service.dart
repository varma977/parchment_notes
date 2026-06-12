import 'package:shared_preferences/shared_preferences.dart';

/// Persists daily focus minutes, session counts and the day streak.
class FocusStatsService {
  static const _kMinutesPrefix = 'focus_minutes_';
  static const _kSessionsPrefix = 'focus_sessions_';
  static const _kStreak = 'focus_streak';
  static const _kLastDay = 'focus_last_day';

  String _dayKey(DateTime day) =>
      '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

  Future<FocusStats> getTodayStats() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _dayKey(DateTime.now());
    return FocusStats(
      minutesToday: prefs.getInt('$_kMinutesPrefix$today') ?? 0,
      sessionsToday: prefs.getInt('$_kSessionsPrefix$today') ?? 0,
      streak: _currentStreak(prefs),
    );
  }

  int _currentStreak(SharedPreferences prefs) {
    final lastDay = prefs.getString(_kLastDay);
    if (lastDay == null) return 0;
    final now = DateTime.now();
    final today = _dayKey(now);
    final yesterday = _dayKey(now.subtract(const Duration(days: 1)));
    // Streak survives only if the last focus day was today or yesterday.
    if (lastDay == today || lastDay == yesterday) {
      return prefs.getInt(_kStreak) ?? 0;
    }
    return 0;
  }

  /// Minutes focused for each of the last 7 days, oldest first.
  Future<List<DayFocus>> getWeekStats() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      final key = _dayKey(day);
      return DayFocus(
        day: day,
        minutes: prefs.getInt('$_kMinutesPrefix$key') ?? 0,
        sessions: prefs.getInt('$_kSessionsPrefix$key') ?? 0,
      );
    });
  }

  Future<FocusStats> recordSession(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final today = _dayKey(now);
    final yesterday = _dayKey(now.subtract(const Duration(days: 1)));

    final minutesToday =
        (prefs.getInt('$_kMinutesPrefix$today') ?? 0) + minutes;
    final sessionsToday = (prefs.getInt('$_kSessionsPrefix$today') ?? 0) + 1;

    final lastDay = prefs.getString(_kLastDay);
    int streak = prefs.getInt(_kStreak) ?? 0;
    if (lastDay != today) {
      streak = lastDay == yesterday ? streak + 1 : 1;
    }

    await prefs.setInt('$_kMinutesPrefix$today', minutesToday);
    await prefs.setInt('$_kSessionsPrefix$today', sessionsToday);
    await prefs.setInt(_kStreak, streak);
    await prefs.setString(_kLastDay, today);

    return FocusStats(
      minutesToday: minutesToday,
      sessionsToday: sessionsToday,
      streak: streak,
    );
  }
}

class DayFocus {
  final DateTime day;
  final int minutes;
  final int sessions;

  const DayFocus({
    required this.day,
    required this.minutes,
    required this.sessions,
  });
}

class FocusStats {
  final int minutesToday;
  final int sessionsToday;
  final int streak;

  const FocusStats({
    required this.minutesToday,
    required this.sessionsToday,
    required this.streak,
  });
}
