import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../data/quran_metadata.dart';
import 'web_audio_helper_stub.dart'
    if (dart.library.js_interop) 'web_audio_helper.dart';

enum RepeatMode { none, verse, surah }

class AudioPlayerService extends ChangeNotifier {
  static const MethodChannel _channel = MethodChannel('com.quranenoor/audio');

  WebAudioHelper? _webAudio;

  bool isVisible = false;
  bool isPlaying = false;
  bool isLoading = false;
  bool isAdhanPreview = false;
  int surahNumber = 1;
  int ayahNumber = 1;
  String reciterId = 'mishary_alafasy';
  int positionMs = 0;
  int durationMs = 0;
  double speed = 1.0;
  double volume = 1.0;
  bool autoPlayNext = true;
  bool continueInBackground = false;
  RepeatMode repeatMode = RepeatMode.none;
  String? errorMessage;

  Timer? _halfAdhanTimer;

  AudioPlayerService() {
    if (kIsWeb) {
      _webAudio = WebAudioHelper(
        onPrepared: (dur) {
          if (dur > 0) durationMs = dur;
          isLoading = false;
          isPlaying = true;
          errorMessage = null;
          notifyListeners();
        },
        onProgress: (pos, dur) {
          positionMs = pos;
          if (dur > 0) durationMs = dur;
          notifyListeners();
        },
        onCompleted: _onTrackCompleted,
        onError: (msg) {
          isLoading = false;
          isPlaying = false;
          errorMessage = 'آڈیو لوڈ نہیں ہو سکی — انٹرنیٹ چیک کریں';
          notifyListeners();
        },
      );
    } else {
      _channel.setMethodCallHandler(_handleNativeCallback);
    }
  }

  double get progress =>
      durationMs > 0 ? (positionMs / durationMs).clamp(0.0, 1.0) : 0.0;

  static Future<void> setKeepScreenOn(bool enabled) async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('setKeepScreenOn', {'enabled': enabled});
    } catch (_) {}
  }

  Future<void> _handleNativeCallback(MethodCall call) async {
    switch (call.method) {
      case 'onPrepared':
        final args = Map<String, dynamic>.from(call.arguments as Map? ?? {});
        durationMs = (args['durationMs'] as num?)?.toInt() ?? 0;
        isLoading = false;
        isPlaying = true;
        errorMessage = null;
        notifyListeners();
        break;
      case 'onProgress':
        final args = Map<String, dynamic>.from(call.arguments as Map? ?? {});
        positionMs = (args['positionMs'] as num?)?.toInt() ?? positionMs;
        final d = (args['durationMs'] as num?)?.toInt() ?? 0;
        if (d > 0) durationMs = d;
        notifyListeners();
        break;
      case 'onCompleted':
        _onTrackCompleted();
        break;
      case 'onError':
        isLoading = false;
        isPlaying = false;
        errorMessage = 'آڈیو لوڈ نہیں ہو سکی — انٹرنیٹ چیک کریں';
        notifyListeners();
        break;
    }
  }

  void _onTrackCompleted() {
    if (isAdhanPreview) {
      stopAdhanPreview();
      return;
    }

    if (repeatMode == RepeatMode.verse) {
      playAyah(surahNumber, ayahNumber, reciterId: reciterId);
      return;
    }

    if (autoPlayNext) {
      final meta = getSurahMeta(surahNumber);
      if (ayahNumber < meta.numberOfAyahs) {
        playAyah(surahNumber, ayahNumber + 1, reciterId: reciterId);
        return;
      } else if (repeatMode == RepeatMode.surah) {
        playAyah(surahNumber, 1, reciterId: reciterId);
        return;
      } else if (surahNumber < 114) {
        playAyah(surahNumber + 1, 1, reciterId: reciterId);
        return;
      }
    }

    isPlaying = false;
    positionMs = 0;
    notifyListeners();
  }

  Future<void> playAyah(int surah, int ayah, {String? reciterId}) async {
    _halfAdhanTimer?.cancel();
    isAdhanPreview = false;
    surahNumber = surah.clamp(1, 114);
    final meta = getSurahMeta(surahNumber);
    ayahNumber = ayah.clamp(1, meta.numberOfAyahs);
    if (reciterId != null) this.reciterId = reciterId;

    isVisible = true;
    isLoading = true;
    isPlaying = false;
    positionMs = 0;
    durationMs = 0;
    errorMessage = null;
    notifyListeners();

    final reciter = getReciterById(this.reciterId);
    final url = reciter.ayahUrl(surahNumber, ayahNumber);

    if (kIsWeb) {
      await _webAudio?.play(url, speed: speed, volume: volume);
      return;
    }

    try {
      await _channel.invokeMethod('setVolume', {'volume': volume});
      await _channel.invokeMethod('setSpeed', {'speed': speed});
      await _channel.invokeMethod('play', {
        'url': url,
        'title': 'سورۃ ${meta.nameAr} — آیت $ayahNumber',
        'subtitle': reciter.arabicName,
        'isAdhan': false,
      });
    } catch (_) {
      isLoading = false;
      isPlaying = false;
      errorMessage = 'آڈیو پلے بیک ایرر';
      notifyListeners();
    }
  }

  Future<void> previewAdhan({
    required String voiceId,
    required String adhanLength, // 'full' | 'half'
  }) async {
    _halfAdhanTimer?.cancel();
    final voice = getAdhanVoiceById(voiceId);
    isAdhanPreview = true;
    isLoading = true;
    isPlaying = false;
    errorMessage = null;
    notifyListeners();

    if (kIsWeb) {
      await _webAudio?.play(voice.url, speed: 1.0, volume: volume);
      if (adhanLength == 'half') {
        _halfAdhanTimer = Timer(const Duration(seconds: 28), () {
          stopAdhanPreview();
        });
      }
      return;
    }

    try {
      await _channel.invokeMethod('setVolume', {'volume': volume});
      await _channel.invokeMethod('setSpeed', {'speed': 1.0});
      await _channel.invokeMethod('play', {
        'url': voice.url,
        'title': '🕌 اذان — ${voice.nameUr}',
        'subtitle': adhanLength == 'half' ? 'آدھی / مختصر اذان' : 'مکمل اذان',
        'isAdhan': true,
      });

      if (adhanLength == 'half') {
        _halfAdhanTimer = Timer(const Duration(seconds: 28), () {
          stopAdhanPreview();
        });
      }
    } catch (_) {
      isAdhanPreview = false;
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> stopAdhanPreview() async {
    _halfAdhanTimer?.cancel();
    isAdhanPreview = false;
    isPlaying = false;
    isLoading = false;
    if (kIsWeb) {
      _webAudio?.stop();
    } else {
      try {
        await _channel.invokeMethod('stop');
      } catch (_) {}
    }
    notifyListeners();
  }

  /// Soft wooden Tasbeeh bead click sound (also used as the crisp general notification sound)
  Future<void> playTasbeehClick() async {
    if (kIsWeb) {
      _webAudio?.playShortClick('assets/assets/sounds/tasbeeh_click.wav');
    } else {
      try {
        await _channel.invokeMethod('playTasbeehClick');
      } catch (_) {}
    }
  }

  /// Crisp water droplet ("pani ka qatra") sound for Dil Ki Tasbeeh
  Future<void> playWaterDrop() async {
    if (kIsWeb) {
      _webAudio?.playShortClick('assets/assets/sounds/water_drop.wav');
    } else {
      try {
        await _channel.invokeMethod('playTasbeehClick');
      } catch (_) {}
    }
  }

  /// Gentle Tasbeeh-style click sound for all general app notifications (replaces Allahu Akbar)
  Future<void> playNotificationClickSound() => playTasbeehClick();

  /// Alias kept for backward compatibility
  Future<void> playShortTakbeerSound() => playTasbeehClick();

  Future<void> togglePlay() async {
    if (isLoading) return;
    if (isPlaying) {
      isPlaying = false;
      notifyListeners();
      if (kIsWeb) {
        _webAudio?.pause();
      } else {
        try {
          await _channel.invokeMethod('pause');
        } catch (_) {}
      }
    } else if (durationMs > 0) {
      isPlaying = true;
      notifyListeners();
      if (kIsWeb) {
        await _webAudio?.resume();
      } else {
        try {
          await _channel.invokeMethod('resume');
        } catch (_) {
          await playAyah(surahNumber, ayahNumber, reciterId: reciterId);
        }
      }
    } else {
      await playAyah(surahNumber, ayahNumber, reciterId: reciterId);
    }
  }

  Future<void> nextAyah() async {
    final meta = getSurahMeta(surahNumber);
    if (ayahNumber < meta.numberOfAyahs) {
      await playAyah(surahNumber, ayahNumber + 1, reciterId: reciterId);
    } else if (surahNumber < 114) {
      await playAyah(surahNumber + 1, 1, reciterId: reciterId);
    }
  }

  Future<void> prevAyah() async {
    if (ayahNumber > 1) {
      await playAyah(surahNumber, ayahNumber - 1, reciterId: reciterId);
    } else if (surahNumber > 1) {
      final prevMeta = getSurahMeta(surahNumber - 1);
      await playAyah(surahNumber - 1, prevMeta.numberOfAyahs, reciterId: reciterId);
    }
  }

  Future<void> seek(double fraction) async {
    if (durationMs <= 0) return;
    final targetMs = (fraction.clamp(0.0, 1.0) * durationMs).round();
    positionMs = targetMs;
    notifyListeners();
    if (kIsWeb) {
      _webAudio?.seek(targetMs);
    } else {
      try {
        await _channel.invokeMethod('seek', {'positionMs': targetMs});
      } catch (_) {}
    }
  }

  Future<void> setSpeed(double newSpeed) async {
    speed = newSpeed.clamp(0.5, 2.0);
    notifyListeners();
    if (kIsWeb) {
      _webAudio?.setSpeed(speed);
    } else {
      try {
        await _channel.invokeMethod('setSpeed', {'speed': speed});
      } catch (_) {}
    }
  }

  Future<void> setVolume(double newVolume) async {
    volume = newVolume.clamp(0.0, 1.0);
    notifyListeners();
    if (kIsWeb) {
      _webAudio?.setVolume(volume);
    } else {
      try {
        await _channel.invokeMethod('setVolume', {'volume': volume});
      } catch (_) {}
    }
  }

  void setReciter(String id) {
    reciterId = id;
    if (isVisible && (isPlaying || isLoading)) {
      playAyah(surahNumber, ayahNumber, reciterId: id);
    } else {
      notifyListeners();
    }
  }

  void toggleAutoPlayNext() {
    autoPlayNext = !autoPlayNext;
    notifyListeners();
  }

  void toggleContinueInBackground() {
    continueInBackground = !continueInBackground;
    notifyListeners();
  }

  void cycleRepeatMode() {
    final values = RepeatMode.values;
    repeatMode = values[(values.indexOf(repeatMode) + 1) % values.length];
    notifyListeners();
  }

  Future<void> closePlayer() async {
    _halfAdhanTimer?.cancel();
    isVisible = false;
    isPlaying = false;
    isLoading = false;
    isAdhanPreview = false;
    positionMs = 0;
    durationMs = 0;
    errorMessage = null;
    notifyListeners();
    if (kIsWeb) {
      _webAudio?.stop();
    } else {
      try {
        await _channel.invokeMethod('stop');
      } catch (_) {}
    }
  }
}
