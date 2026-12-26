import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'share_service_stub.dart'
    if (dart.library.js_interop) 'share_service_web.dart';

/// Cross-platform helper for opening Play Store links, sharing to WhatsApp,
/// and exporting/sharing rendered card PNG images.
class ShareService {
  static const String kPlayStoreUrl =
      'https://play.google.com/store/apps/details?id=com.quranenoor.app&pcampaignid=web_share';
  static const String kShortPlayStoreLabel = 'play.google.com/.../com.quranenoor.app';

  static const MethodChannel _channel = MethodChannel('com.quranenoor/audio');

  static Future<void> openUrl(String url) async {
    if (kIsWeb) {
      openUrlWeb(url);
      return;
    }
    try {
      await _channel.invokeMethod('openExternalUrl', {'url': url});
    } catch (_) {}
  }

  static Future<void> openPlayStore() => openUrl(kPlayStoreUrl);

  static Future<void> shareTextOnWhatsApp(String text) async {
    final encoded = Uri.encodeComponent(text);
    final waUrl = 'https://wa.me/?text=$encoded';
    await openUrl(waUrl);
  }

  /// Exports a rendered card PNG (downloads on Web, or shares on Android via native intent)
  /// and opens WhatsApp with the formatted message + clickable Play Store link.
  static Future<void> shareCardOnWhatsApp({
    required Uint8List? pngBytes,
    required String captionText,
    String fileName = 'noor_e_quran_daily_ayah.png',
    bool alsoDownloadOnWeb = true,
  }) async {
    if (kIsWeb) {
      if (alsoDownloadOnWeb && pngBytes != null && pngBytes.isNotEmpty) {
        downloadPngWeb(pngBytes, fileName);
      }
      await shareTextOnWhatsApp(captionText);
      return;
    }
    try {
      await _channel.invokeMethod('shareCardToWhatsApp', {
        'bytes': pngBytes,
        'text': captionText,
        'fileName': fileName,
      });
    } catch (_) {
      await shareTextOnWhatsApp(captionText);
    }
  }

  static Future<void> downloadCardPngOnly(
    Uint8List pngBytes, {
    String fileName = 'noor_e_quran_daily_ayah.png',
  }) async {
    if (kIsWeb) {
      downloadPngWeb(pngBytes, fileName);
      return;
    }
    try {
      await _channel.invokeMethod('shareCardToWhatsApp', {
        'bytes': pngBytes,
        'text': '✨ نورِ قرآن — آج کی منتخب آیت\n📲 $kPlayStoreUrl',
        'fileName': fileName,
      });
    } catch (_) {}
  }
}
