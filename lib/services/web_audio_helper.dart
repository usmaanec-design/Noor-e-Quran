import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart' as web;

class WebAudioHelper {
  final void Function(int durationMs) onPrepared;
  final void Function(int positionMs, int durationMs) onProgress;
  final void Function() onCompleted;
  final void Function(String message) onError;

  web.HTMLAudioElement? _audio;
  Timer? _progressTimer;
  double _speed = 1.0;
  double _volume = 1.0;

  WebAudioHelper({
    required this.onPrepared,
    required this.onProgress,
    required this.onCompleted,
    required this.onError,
  }) {
    _audio = web.HTMLAudioElement()..preload = 'auto';

    _audio!.onloadedmetadata = ((web.Event _) {
      final a = _audio;
      if (a == null) return;
      a.playbackRate = _speed;
      a.volume = _volume;
      final dur = a.duration.isFinite ? (a.duration * 1000).round() : 0;
      onPrepared(dur);
    }).toJS;

    _audio!.onplaying = ((web.Event _) {
      final a = _audio;
      if (a == null) return;
      a.playbackRate = _speed;
      a.volume = _volume;
      final dur = a.duration.isFinite ? (a.duration * 1000).round() : 0;
      onPrepared(dur);
      _startProgressTimer();
    }).toJS;

    _audio!.onended = ((web.Event _) {
      _progressTimer?.cancel();
      onCompleted();
    }).toJS;

    _audio!.onerror = ((web.Event _) {
      final a = _audio;
      if (a == null || a.src.isEmpty) return;
      _progressTimer?.cancel();
      onError('Audio stream error');
    }).toJS;
  }

  void _startProgressTimer() {
    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final a = _audio;
      if (a == null || a.paused) return;
      final pos = (a.currentTime * 1000).round();
      final dur = a.duration.isFinite ? (a.duration * 1000).round() : 0;
      onProgress(pos, dur);
    });
  }

  Future<void> play(String url, {double speed = 1.0, double volume = 1.0}) async {
    _speed = speed.clamp(0.5, 2.0);
    _volume = volume.clamp(0.0, 1.0);
    final a = _audio;
    if (a == null) return;
    _progressTimer?.cancel();
    a.pause();
    a.src = url;
    a.playbackRate = _speed;
    a.volume = _volume;
    a.load();
    try {
      await a.play().toDart;
    } catch (e) {
      onError(e.toString());
    }
  }

  void pause() {
    _progressTimer?.cancel();
    _audio?.pause();
  }

  Future<void> resume() async {
    final a = _audio;
    if (a == null) return;
    a.playbackRate = _speed;
    a.volume = _volume;
    try {
      await a.play().toDart;
      _startProgressTimer();
    } catch (e) {
      onError(e.toString());
    }
  }

  void stop() {
    _progressTimer?.cancel();
    final a = _audio;
    if (a == null) return;
    a.pause();
    a.removeAttribute('src');
    a.load();
  }

  void seek(int positionMs) {
    final a = _audio;
    if (a == null) return;
    a.currentTime = positionMs / 1000.0;
  }

  void setSpeed(double speed) {
    _speed = speed.clamp(0.5, 2.0);
    if (_audio != null) _audio!.playbackRate = _speed;
  }

  void setVolume(double volume) {
    _volume = volume.clamp(0.0, 1.0);
    if (_audio != null) _audio!.volume = _volume;
  }

  void playShortClick(String assetUrl) {
    try {
      final clickAudio = web.HTMLAudioElement()
        ..src = assetUrl
        ..volume = 0.75;
      clickAudio.play();
    } catch (_) {}
  }

  void dispose() {
    stop();
    _audio = null;
  }
}
