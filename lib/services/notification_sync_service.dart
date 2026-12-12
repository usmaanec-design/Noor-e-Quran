import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../data/expanded_islamic_data.dart';
import '../data/quran_metadata.dart';
import '../models/quran_models.dart';
import 'prayer_time_service.dart';

/// Synchronizes all Azan alarms, 30-min post-Azan Prayer Check alerts,
/// Daily Ayah, and Daily Hadith notifications with the native Android AlarmManager.
class NotificationSyncService {
  static const MethodChannel _channel = MethodChannel('com.quranenoor/audio');

  static Future<void> syncAlarms(AppSettings settings) async {
    if (kIsWeb) return;

    if (!settings.notificationsEnabled) {
      try {
        await _channel.invokeMethod('cancelAllAlarms');
      } catch (_) {}
      return;
    }

    final now = DateTime.now();
    final alarms = <Map<String, dynamic>>[];
    int nextId = 9001;

    final adhanUrl = settings.adhanVoiceId == 'silent'
        ? ''
        : getAdhanVoiceById(settings.adhanVoiceId).url;

    // Schedule next 3 days of Azan + 30-min Prayer Check reminders
    for (int dayOffset = 0; dayOffset < 3; dayOffset++) {
      final date = DateTime(now.year, now.month, now.day).add(Duration(days: dayOffset));
      final prayers = PrayerTimeService.calculateForDate(
        date,
        latitude: settings.latitude,
        longitude: settings.longitude,
        asrMethod: settings.asrMethod,
      );

      for (final p in prayers) {
        if (!p.isFard) continue;
        final prayerEnabled = settings.prayerAlarms[p.key] ?? true;
        if (!prayerEnabled) continue;

        if (p.time.isAfter(now.add(const Duration(seconds: 5)))) {
          alarms.add({
            'id': nextId++,
            'type': 'adhan',
            'triggerAtMs': p.time.millisecondsSinceEpoch,
            'title': '🕌 اذانِ ${p.nameUr} — نورِ قرآن',
            'body': 'نمازِ ${p.nameUr} کا وقت ہو گیا ہے',
            'prayerKey': p.key,
            'prayerNameUr': p.nameUr,
            'adhanUrl': adhanUrl,
            'adhanLength': settings.adhanLength,
          });
        }

        if (settings.reminder30Min) {
          final checkTime = p.time.add(const Duration(minutes: 30));
          if (checkTime.isAfter(now.add(const Duration(seconds: 5)))) {
            alarms.add({
              'id': nextId++,
              'type': 'prayer_check',
              'triggerAtMs': checkTime.millisecondsSinceEpoch,
              'title': '🕌 کیا آپ نے نمازِ ${p.nameUr} پڑھ لی؟',
              'body': 'یہیں سے ہاں یا نہیں منتخب کریں',
              'prayerKey': p.key,
              'prayerNameUr': p.nameUr,
            });
          }
        }
      }

      // Daily Ayah at 08:30 AM
      if (settings.dailyAyatNotif) {
        final ayahTime = DateTime(date.year, date.month, date.day, 8, 30);
        if (ayahTime.isAfter(now.add(const Duration(seconds: 5)))) {
          final idx = (date.day + date.month * 7) % kHundredAyahs.length;
          final item = kHundredAyahs[idx];
          alarms.add({
            'id': nextId++,
            'type': 'daily_ayah',
            'triggerAtMs': ayahTime.millisecondsSinceEpoch,
            'title': '✨ آج کی قرآنی آیت — ${item.reference}',
            'body': item.urdu,
          });
        }
      }

      // Daily Hadith at 06:00 PM
      if (settings.dailyHadithNotif) {
        final hadithTime = DateTime(date.year, date.month, date.day, 18, 0);
        if (hadithTime.isAfter(now.add(const Duration(seconds: 5)))) {
          final idx = (date.day + date.month * 5) % kFortyHadiths.length;
          final item = kFortyHadiths[idx];
          alarms.add({
            'id': nextId++,
            'type': 'daily_hadith',
            'triggerAtMs': hadithTime.millisecondsSinceEpoch,
            'title': '📖 آج کی حدیثِ مبارکہ — ${item.titleUr}',
            'body': item.urdu,
          });
        }
      }
    }

    try {
      await _channel.invokeMethod('scheduleAlarms', {
        'alarmsJson': jsonEncode(alarms),
      });
    } catch (_) {}
  }

  static Future<void> showTestNotification() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('requestNotificationPermission');
      await _channel.invokeMethod('showTestNotification', {
        'title': '🕌 نورِ قرآن — نوٹیفکیشن فعال ہیں',
        'body': 'الحمد للہ! تمام اذان، نماز یاد دہانی، روزانہ آیت اور حدیث کے نوٹیفکیشنز آن ہیں۔',
      });
    } catch (_) {}
  }

  static Future<void> showTestAdhanNotification(AppSettings settings) async {
    if (kIsWeb) return;
    final adhanUrl = settings.adhanVoiceId == 'silent'
        ? ''
        : getAdhanVoiceById(settings.adhanVoiceId).url;
    try {
      await _channel.invokeMethod('requestNotificationPermission');
      await _channel.invokeMethod('showTestAdhanNotification', {
        'prayerNameUr': 'ظہر (ٹیسٹ)',
        'adhanUrl': adhanUrl,
        'adhanLength': settings.adhanLength,
      });
    } catch (_) {}
  }

  static Future<void> stopBackgroundAdhan() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('stopBackgroundAdhan');
    } catch (_) {}
  }

  static Future<bool> areNotificationsEnabled() async {
    if (kIsWeb) return true;
    try {
      final res = await _channel.invokeMethod<bool>('areNotificationsEnabled');
      return res ?? true;
    } catch (_) {
      return true;
    }
  }

  static Future<void> openNotificationSettings() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('openNotificationSettings');
    } catch (_) {}
  }
}
