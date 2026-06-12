import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Swaps the launcher icon to a countdown variant while a focus session
/// runs, then restores the user's chosen icon.
///
/// Android closes the task that was launched from an icon alias the moment
/// that alias is disabled, so swapping while the app is visible would kill
/// the app in the user's hands. Swaps are therefore *deferred*: callers only
/// record the desired icon, and it is applied when the app moves to the
/// background (the forced task restart is invisible there, and the running
/// session is persisted by wall clock so nothing is lost).
class AppIconService with WidgetsBindingObserver {
  static const _channel = MethodChannel('com.localhostsoftwares.notes/icon');
  static const _kUserIcon = 'user_app_icon';

  /// Minute values that have a pre-baked icon, ascending.
  static const List<int> _buckets = [
    1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 15, 20, 25, 30, 45,
  ];

  String? _desired; // null = the user's own icon
  bool _dirty = false;

  /// Start watching the app lifecycle. Call once at startup.
  void init() {
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      apply();
    }
  }

  /// Record the countdown icon for the remaining time. Applied on next
  /// background. Safe to call every tick — no-op until the bucket changes.
  void requestTimerIcon(int remainingSeconds) {
    final minutes = (remainingSeconds / 60).ceil();
    final bucket = _buckets.firstWhere(
      (b) => b >= minutes,
      orElse: () => _buckets.last,
    );
    final name = 'Timer-$bucket';
    if (_desired == name) return;
    _desired = name;
    _dirty = true;
  }

  /// Record that the user's own icon should come back (session over).
  void requestUserIcon() {
    if (_desired == null && !_dirty) return;
    _desired = null;
    _dirty = true;
  }

  /// Apply the pending icon change. Only call when the app is not visible.
  Future<void> apply() async {
    if (!_dirty) return;
    try {
      await _channel.invokeMethod('setIcon', _desired ?? await _userIcon());
      _dirty = false;
    } catch (_) {} // unsupported platform
  }

  /// Call on app start: if the launcher still shows a countdown icon from a
  /// session that no longer exists, queue the user's icon for restore.
  Future<void> resetIfStale({required bool hasActiveSession}) async {
    if (hasActiveSession) return;
    try {
      final current = await _channel.invokeMethod<String?>('getIcon');
      if (current != null && current.startsWith('Timer-')) {
        requestUserIcon();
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
