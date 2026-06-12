import 'package:audioplayers/audioplayers.dart';

/// Plays the ticking loop and phase-completion chimes for focus sessions.
class FocusSoundService {
  final AudioPlayer _tickPlayer = AudioPlayer();
  final AudioPlayer _chimePlayer = AudioPlayer();

  bool _tickMuted = true;
  bool _ticking = false;

  bool get tickMuted => _tickMuted;

  Future<void> startTicking() async {
    _ticking = true;
    if (_tickMuted) return;
    await _tickPlayer.setReleaseMode(ReleaseMode.loop);
    await _tickPlayer.setVolume(0.5);
    await _tickPlayer.play(AssetSource('sounds/tick.wav'));
  }

  Future<void> stopTicking() async {
    _ticking = false;
    await _tickPlayer.stop();
  }

  Future<void> setTickMuted(bool muted) async {
    _tickMuted = muted;
    if (muted) {
      await _tickPlayer.stop();
    } else if (_ticking) {
      await startTicking();
    }
  }

  Future<void> playFocusComplete() async {
    await _chimePlayer.play(AssetSource('sounds/chime.wav'), volume: 0.8);
  }

  Future<void> playBreakOver() async {
    await _chimePlayer.play(AssetSource('sounds/soft_bell.wav'), volume: 0.8);
  }

  Future<void> dispose() async {
    await _tickPlayer.dispose();
    await _chimePlayer.dispose();
  }
}
