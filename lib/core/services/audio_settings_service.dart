import 'dart:async';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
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

  AudioPool? _tapPool;
  AudioPool? _backPool;
  Future<void>? _poolInitFuture;
  bool _poolInitFailed = false;
  final Map<String, Uint8List> _noteCache = {};
  final List<AudioPlayer> _notePlayers = List.generate(3, (_) => AudioPlayer());
  final AudioPlayer _assetPlayer = AudioPlayer();
  int _nextNotePlayerIndex = 0;

  bool get musicEnabled => _musicEnabled;
  bool get effectsEnabled => _effectsEnabled;
  double get volume => _volume;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _musicEnabled = prefs.getBool(_musicKey) ?? true;
    _effectsEnabled = prefs.getBool(_effectsKey) ?? true;
    _volume = prefs.getDouble(_volumeKey) ?? 0.7;
    notifyListeners();

    if (_effectsEnabled) {
      unawaited(_ensurePools());
    }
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

    if (value) {
      unawaited(_ensurePools());
    }
  }

  Future<void> setVolume(double value) async {
    _volume = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_volumeKey, value);
  }

  Future<void> playTap() async {
    if (!_effectsEnabled) return;
    await HapticFeedback.selectionClick();

    if (await _playPoolSound(() => _tapPool)) return;
    await Future<void>.delayed(const Duration(milliseconds: 8));
    await SystemSound.play(SystemSoundType.click);
  }

  Future<void> playBack() async {
    if (!_effectsEnabled) return;
    await HapticFeedback.lightImpact();

    if (await _playPoolSound(() => _backPool)) return;
    await Future<void>.delayed(const Duration(milliseconds: 12));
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

  Future<void> playAsset(String path) async {
    if (!_effectsEnabled) return;
    await HapticFeedback.selectionClick();

    try {
      await _assetPlayer.stop();
      await _assetPlayer.setReleaseMode(ReleaseMode.stop);
      await _assetPlayer.play(
        AssetSource(path),
        volume: _volume.clamp(0.0, 1.0),
      );
    } catch (_) {
      await SystemSound.play(SystemSoundType.click);
    }
  }

  Future<void> playNote(
    double frequency, {
    String? assetKey,
    Duration duration = const Duration(milliseconds: 460),
  }) async {
    if (!_effectsEnabled) return;
    await HapticFeedback.selectionClick();

    final clampedDuration = duration.inMilliseconds.clamp(180, 1200);
    final cacheKey = '${frequency.toStringAsFixed(2)}-$clampedDuration';
    final bytes = _noteCache.putIfAbsent(
      cacheKey,
      () => _buildToneWaveBytes(
        frequency: frequency,
        durationMs: clampedDuration,
      ),
    );

    final player = _notePlayers[_nextNotePlayerIndex];
    _nextNotePlayerIndex = (_nextNotePlayerIndex + 1) % _notePlayers.length;

    try {
      await player.stop();
      await player.setReleaseMode(ReleaseMode.stop);
      if (assetKey != null) {
        await player.play(
          AssetSource('sfx/notes/$assetKey.wav'),
          volume: _volume.clamp(0.0, 1.0),
          mode: PlayerMode.lowLatency,
        );
      } else {
        await player.play(
          BytesSource(bytes, mimeType: 'audio/wav'),
          volume: _volume.clamp(0.0, 1.0),
          mode: PlayerMode.lowLatency,
        );
      }
    } catch (_) {
      try {
        await player.play(
          BytesSource(bytes, mimeType: 'audio/wav'),
          volume: _volume.clamp(0.0, 1.0),
          mode: PlayerMode.lowLatency,
        );
      } catch (_) {
        await Future<void>.delayed(const Duration(milliseconds: 8));
        await SystemSound.play(SystemSoundType.click);
      }
    }
  }

  Future<void> _ensurePools() {
    final existing = _poolInitFuture;
    if (existing != null) return existing;

    final future = _initPools();
    _poolInitFuture = future;
    return future;
  }

  Future<void> _initPools() async {
    if (_poolInitFailed) return;

    try {
      _tapPool ??= await AudioPool.createFromAsset(
        path: 'sfx/tap.wav',
        minPlayers: 2,
        maxPlayers: 4,
      );
      _backPool ??= await AudioPool.createFromAsset(
        path: 'sfx/back.wav',
        minPlayers: 1,
        maxPlayers: 3,
      );
    } catch (_) {
      _poolInitFailed = true;
    }
  }

  Future<bool> _playPoolSound(AudioPool? Function() getPool) async {
    if (_poolInitFailed) return false;

    try {
      await _ensurePools();
      final readyPool = getPool();
      if (readyPool == null) return false;
      await readyPool.start(volume: _volume.clamp(0.0, 1.0));
      return true;
    } catch (_) {
      _poolInitFailed = true;
      return false;
    }
  }

  Uint8List _buildToneWaveBytes({
    required double frequency,
    required int durationMs,
  }) {
    const sampleRate = 22050;
    final sampleCount = (sampleRate * (durationMs / 1000)).round();
    final dataLength = sampleCount * 2;
    final buffer = ByteData(44 + dataLength);

    void writeAscii(int offset, String value) {
      for (var i = 0; i < value.length; i++) {
        buffer.setUint8(offset + i, value.codeUnitAt(i));
      }
    }

    writeAscii(0, 'RIFF');
    buffer.setUint32(4, 36 + dataLength, Endian.little);
    writeAscii(8, 'WAVE');
    writeAscii(12, 'fmt ');
    buffer.setUint32(16, 16, Endian.little);
    buffer.setUint16(20, 1, Endian.little);
    buffer.setUint16(22, 1, Endian.little);
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, sampleRate * 2, Endian.little);
    buffer.setUint16(32, 2, Endian.little);
    buffer.setUint16(34, 16, Endian.little);
    writeAscii(36, 'data');
    buffer.setUint32(40, dataLength, Endian.little);

    for (var i = 0; i < sampleCount; i++) {
      final time = i / sampleRate;
      final progress = i / sampleCount;
      final attack = math.min(progress / 0.06, 1.0);
      final decay = math.pow(1 - progress, 1.8).toDouble();
      final envelope = attack * decay;

      final base = math.sin(2 * math.pi * frequency * time);
      final overtone = math.sin(2 * math.pi * frequency * 2 * time) * 0.28;
      final shimmer = math.sin(2 * math.pi * frequency * 3 * time) * 0.12;
      final sample = (base + overtone + shimmer) * envelope * 0.6;
      final pcm = (sample * 32767).round().clamp(-32768, 32767);
      buffer.setInt16(44 + (i * 2), pcm, Endian.little);
    }

    return buffer.buffer.asUint8List();
  }

  @override
  void dispose() {
    unawaited(_tapPool?.dispose());
    unawaited(_backPool?.dispose());
    unawaited(_assetPlayer.dispose());
    for (final player in _notePlayers) {
      unawaited(player.dispose());
    }
    super.dispose();
  }
}
