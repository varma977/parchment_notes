import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Swaps the launcher icon to a countdown variant while a focus session
/// runs, then restores the user's chosen icon.
///
/// Android only — uses the same activity-alias channel as the icon
/// switcher in settings. Launchers refresh icons on their own schedule,
/// so updates land roughly once a minute.
class AppIconService {
  static const _channel = MethodChannel('com.localhostsoftwares.notes/icon');
  static const _kUserIcon = 'user_app_icon';

  /// Minute values that have a pre-baked icon, ascending.
  static const List<int> _buckets = [
    1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 15, 20, 25, 30, 45,
  ];

  String? _lastSet;
  bool _timerActive = false;

  /// Show the countdown icon for the remaining time. No-op until the
  /// bucket changes, so it is safe to call every tick.
  Future<void> showTimerIcon(int remainingSeconds) async {
    final minutes = (remainingSeconds / 60).ceil();
    final bucket = _buckets.firstWhere(
      (b) => b >= minutes,
      orElse: () => _buckets.last,
    );
    final name = 'Timer-$bucket';
    if (_lastSet == name) return;
    try {
      await _channel.invokeMethod('setIcon', name);
      _lastSet = name;
      _timerActive = true;
    } catch (_) {} // unsupported platform
  }

  /// Restore the user's chosen icon after the session ends.
  Future<void> clearTimerIcon() async {
    if (!_timerActive) return;
    try {
      await _channel.invokeMethod('setIcon', await _userIcon());
      _timerActive = false;
      _lastSet = null;
    } catch (_) {}
  }

  /// Call on app start: if the process died mid-session the launcher is
  /// stuck on a countdown icon — put the user's icon back.
  Future<void> resetIfStale() async {
    try {
      final current = await _channel.invokeMethod<String?>('getIcon');
      if (current != null && current.startsWith('Timer-')) {
        await _channel.invokeMethod('setIcon', await _userIcon());
      }
    } catch (_) {}
  }

  /// Remember the icon the user picked in settings.
  static Future<void> saveUserIcon(String? iconName) async {
    final prefs = await SharedPreferences.getInstance();
    if (iconName == null) {
      await prefs.remove(_kUserIcon);
    } else {
      await prefs.setString(_kUserIcon, iconName);
    }
  }

  Future<String?> _userIcon() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kUserIcon);
  }
}
