class WebAudioHelper {
  WebAudioHelper({
    required void Function(int durationMs) onPrepared,
    required void Function(int positionMs, int durationMs) onProgress,
    required void Function() onCompleted,
    required void Function(String message) onError,
  });

  Future<void> play(String url, {double speed = 1.0, double volume = 1.0}) async {}
  void pause() {}
  Future<void> resume() async {}
  void stop() {}
  void seek(int positionMs) {}
  void setSpeed(double speed) {}
  void setVolume(double volume) {}
  void playShortClick(String assetUrl) {}
  void dispose() {}
}
