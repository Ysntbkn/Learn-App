import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AudioSettingsService extends ChangeNotifier {
  static const _musicKey = 'music_enabled';
  static const _effectsKey = 'effects_enabled';
  static const _volumeKey = 'volume_level';

  bool _musicEnabled = true;
  bool _effectsEnabled = true;
  double _volume = 0.7;

  bool get musicEnabled => _musicEnabled;
  bool get effectsEnabled => _effectsEnabled;
  double get volume => _volume;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _musicEnabled = prefs.getBool(_musicKey) ?? true;
    _effectsEnabled = prefs.getBool(_effectsKey) ?? true;
    _volume = prefs.getDouble(_volumeKey) ?? 0.7;
    notifyListeners();
  }

  Future<void> toggleMusic(bool value) async {
    _musicEnabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_musicKey, value);
  }

  Future<void> toggleEffects(bool value) async {
    _effectsEnabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_effectsKey, value);
  }

  Future<void> setVolume(double value) async {
    _volume = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_volumeKey, value);
  }

  Future<void> playTap() async {
    if (!_effectsEnabled) return;
    await SystemSound.play(SystemSoundType.click);
  }

  Future<void> playSuccess() async {
    if (!_effectsEnabled) return;
    await HapticFeedback.mediumImpact();
    await SystemSound.play(SystemSoundType.alert);
  }

  Future<void> playError() async {
    if (!_effectsEnabled) return;
    await HapticFeedback.selectionClick();
  }
}
