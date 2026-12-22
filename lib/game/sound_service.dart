import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class SoundService {
  SoundService({
    this.soundEnabled = true,
    this.hapticsEnabled = true,
  });

  bool soundEnabled;
  bool hapticsEnabled;

  final List<AudioPlayer> _pool = [];
  int _cursor = 0;

  AudioPlayer _nextPlayer() {
    if (_pool.length < 6) {
      final p = AudioPlayer();
      p.setReleaseMode(ReleaseMode.stop);
      _pool.add(p);
      return p;
    }
    final p = _pool[_cursor % _pool.length];
    _cursor++;
    return p;
  }

  Future<void> _play(String file, {double volume = 0.75}) async {
    if (!soundEnabled) return;
    try {
      final player = _nextPlayer();
      await player.stop();
      await player.setVolume(volume);
      await player.play(AssetSource('audio/$file'));
    } catch (_) {
      // Audio playback may fail in headless tests; fail silently.
    }
  }

  Future<void> button() async {
    await _play('button.wav', volume: 0.45);
    lightHaptic();
  }

  Future<void> pick() async {
    await _play('pick.wav', volume: 0.50);
    lightHaptic();
  }

  Future<void> place() async {
    await _play('place.wav', volume: 0.70);
    mediumHaptic();
  }

  Future<void> clear(int lines, int combo) async {
    if (combo >= 3 || lines >= 3) {
      await _play('combo.wav', volume: 0.90);
      heavyHaptic();
    } else if (lines == 2 || combo == 2) {
      await _play('clear2.wav', volume: 0.85);
      heavyHaptic();
    } else {
      await _play('clear1.wav', volume: 0.78);
      mediumHaptic();
    }
  }

  Future<void> coin() => _play('coin.wav', volume: 0.65);

  Future<void> powerUp() async {
    await _play('powerup.wav', volume: 0.80);
    heavyHaptic();
  }

  Future<void> hammer() async {
    await _play('hammer.wav', volume: 0.85);
    heavyHaptic();
  }

  Future<void> gameOver() async {
    await _play('gameover.wav', volume: 0.78);
    heavyHaptic();
  }

  void lightHaptic() {
    if (!hapticsEnabled) return;
    try {
      HapticFeedback.selectionClick();
    } catch (_) {}
  }

  void mediumHaptic() {
    if (!hapticsEnabled) return;
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
  }

  void heavyHaptic() {
    if (!hapticsEnabled) return;
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  void dispose() {
    for (final p in _pool) {
      p.dispose();
    }
    _pool.clear();
  }
}
