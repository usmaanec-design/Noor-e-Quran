import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/quran_metadata.dart';
import '../services/app_state.dart';
import '../services/audio_player_service.dart';
import '../services/notification_sync_service.dart';
import '../theme/app_theme.dart';

/// Clean, Disciplined Settings Screen:
/// Shows ONLY neat collapsed heading rows. Tapping any row opens its full dedicated settings page!
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _openSubPage(BuildContext context, String title, Widget body) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          ),
          body: body,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final s = appState.settings;
    final reciter = getReciterById(s.reciterId);

    final rows = <({
      String title,
      String subtitle,
      IconData icon,
      Color color,
      VoidCallback onTap
    })>[
      (
        title: 'اذان الارم اور نوٹیفکیشنز',
        subtitle: s.notificationsEnabled
            ? 'آن • ${s.adhanLength == 'half' ? 'آدھی اذان' : 'مکمل اذان'} • ہلکی تسبیح کلک آواز'
            : 'مکمل بند',
        icon: Icons.notifications_active_rounded,
        color: AppColors.emeraldDeep,
        onTap: () => _openSubPage(context, 'اذان الارم اور نوٹیفکیشنز', const _NotificationsSubPage()),
      ),
      (
        title: 'قرآن مجید، فونٹس اور تجوید',
        subtitle: '${reciter.arabicName} • ${s.arabicFontSize.round()}px • تجوید ${s.tajweedColors ? "آن" : "بند"}',
        icon: Icons.menu_book_rounded,
        color: const Color(0xFF0F766E),
        onTap: () => _openSubPage(context, 'قرآن مجید، فونٹس اور تجوید', const _QuranSettingsSubPage()),
      ),
      (
        title: 'ظاہری شکل اور تھیم',
        subtitle: s.themeMode == AppThemeMode.dark
            ? 'ڈارک موڈ'
            : s.themeMode == AppThemeMode.sepia
                ? 'قدیم کاغذی تھیم'
                : 'شارپ لائٹ گرین تھیم',
        icon: Icons.palette_rounded,
        color: const Color(0xFFD97706),
        onTap: () => _openSubPage(context, 'ظاہری شکل اور تھیم', const _ThemeSubPage()),
      ),
      (
        title: 'نماز کے اوقات اور مسلک',
        subtitle: '${s.asrMethod == 'Hanafi' ? 'حنفی' : 'شافعی'} • ${s.cityName}',
        icon: Icons.mosque_rounded,
        color: const Color(0xFF0284C7),
        onTap: () => _openSubPage(context, 'نماز کے اوقات اور مسلک', const _PrayerMethodSubPage()),
      ),
      (
        title: 'خشوع / فوکس موڈ (Focus Mode)',
        subtitle: appState.focusButtonVisible
            ? 'فلوٹنگ بٹن آن • ${appState.focusTapToToggle ? "ٹیپ ٹوگل آن" : "ٹیپ ٹوگل بند"}'
            : 'فلوٹنگ بٹن بند',
        icon: Icons.fullscreen_rounded,
        color: const Color(0xFF0D9488),
        onTap: () => _openSubPage(context, 'خشوع / فوکس موڈ سیٹنگز', const _FocusModeSettingsSubPage()),
      ),
      (
        title: 'دعا کی درخواست ڈیٹا مینجمنٹ',
        subtitle: '${appState.communityDuas.length} محفوظ دعائیں • 1 ہفتے بعد خودکار صاف',
        icon: Icons.cleaning_services_rounded,
        color: const Color(0xFFE11D48),
        onTap: () => _openSubPage(context, 'دعا ڈیٹا مینجمنٹ', const _DuaDataSubPage()),
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      physics: const BouncingScrollPhysics(),
      children: [
        Card(
          child: Column(
            children: List.generate(rows.length, (i) {
              final r = rows[i];
              return Column(
                children: [
                  if (i > 0) const Divider(),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [r.color, r.color.withValues(alpha: 0.78)],
                        ),
                        borderRadius: BorderRadius.circular(13),
                        boxShadow: [
                          BoxShadow(
                            color: r.color.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(r.icon, color: Colors.white, size: 21),
                    ),
                    title: Text(
                      r.title,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                    subtitle: Text(
                      r.subtitle,
                      style: const TextStyle(fontSize: 11.5),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_left_rounded),
                    onTap: r.onTap,
                  ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _NotificationsSubPage extends StatelessWidget {
  const _NotificationsSubPage();
  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final audio = context.watch<AudioPlayerService>();
    final s = appState.settings;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('تمام اذان اور نوٹیفکیشنز', style: TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(s.notificationsEnabled ? 'آن — تمام منتخب الرٹس فعال ہیں' : 'مکمل بند — کوئی آواز نہیں آئے گی',
                    style: const TextStyle(fontSize: 11.5)),
                value: s.notificationsEnabled,
                onChanged: (val) {
                  if (!val) audio.stopAdhanPreview();
                  appState.updateSettings(s.copyWith(notificationsEnabled: val));
                },
              ),
              if (s.notificationsEnabled) ...[
                const Divider(),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('اذان کا دورانیہ (مکمل / آدھی اذان)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                      const SizedBox(height: 8),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'full', label: Text('مکمل اذان')),
                          ButtonSegment(value: 'half', label: Text('آدھی اذان (~28s)')),
                        ],
                        selected: {s.adhanLength},
                        onSelectionChanged: (sel) => appState.updateSettings(s.copyWith(adhanLength: sel.first)),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: s.adhanVoiceId,
                              isExpanded: true,
                              decoration: const InputDecoration(labelText: 'مؤذن کی آواز', border: OutlineInputBorder(), isDense: true),
                              items: [
                                ...kAdhanVoices.map((v) => DropdownMenuItem(value: v.id, child: Text(v.nameUr, overflow: TextOverflow.ellipsis))),
                                const DropdownMenuItem(value: 'silent', child: Text('خاموش (صرف نوٹیفکیشن)')),
                              ],
                              onChanged: (val) {
                                if (val == null) return;
                                audio.stopAdhanPreview();
                                appState.updateSettings(s.copyWith(adhanVoiceId: val));
                              },
                            ),
                          ),
                          if (s.adhanVoiceId != 'silent') ...[
                            const SizedBox(width: 8),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: audio.isAdhanPreview ? Colors.redAccent : AppColors.emeraldDeep,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () {
                                if (audio.isAdhanPreview) {
                                  audio.stopAdhanPreview();
                                } else {
                                  audio.previewAdhan(voiceId: s.adhanVoiceId, adhanLength: s.adhanLength);
                                }
                              },
                              icon: Icon(audio.isAdhanPreview ? Icons.stop_rounded : Icons.play_arrow_rounded, size: 18),
                              label: Text(audio.isAdhanPreview ? 'روکیں' : 'سنیں'),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.volume_up_rounded, color: AppColors.emeraldDeep),
                  title: const Text('نوٹیفکیشن کی ہلکی تسبیح کلک آواز', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  subtitle: const Text('تمام عام نوٹیفکیشنز پر نرم اور مختصر تسبیح کلک آواز', style: TextStyle(fontSize: 11)),
                  trailing: FilledButton.tonal(
                    onPressed: () {
                      audio.playNotificationClickSound();
                      NotificationSyncService.showTestNotification();
                    },
                    child: const Text('ٹیسٹ'),
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.emeraldDeep,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            NotificationSyncService.syncAlarms(s);
                            NotificationSyncService.showTestAdhanNotification(s);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('اذان نوٹیفکیشن ٹیسٹ بھیج دیا گیا ہے — تمام الارم فعال ہیں!')),
                            );
                          },
                          icon: const Icon(Icons.notifications_active_rounded, size: 18),
                          label: const Text('اذان نوٹیفکیشن ٹیسٹ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () => NotificationSyncService.openNotificationSettings(),
                        icon: const Icon(Icons.settings_rounded, size: 17),
                        label: const Text('پرمیشن', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('اذان کے 30 منٹ بعد «کیا آپ نے نماز پڑھ لی؟»', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  value: s.reminder30Min,
                  onChanged: (val) => appState.updateSettings(s.copyWith(reminder30Min: val)),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('روزانہ قرآنی آیت کی اطلاع', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  value: s.dailyAyatNotif,
                  onChanged: (val) => appState.updateSettings(s.copyWith(dailyAyatNotif: val)),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('روزانہ حدیث مبارکہ کی اطلاع', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  value: s.dailyHadithNotif,
                  onChanged: (val) => appState.updateSettings(s.copyWith(dailyHadithNotif: val)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _QuranSettingsSubPage extends StatelessWidget {
  const _QuranSettingsSubPage();
  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final audio = context.watch<AudioPlayerService>();
    final s = appState.settings;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  value: s.reciterId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'قاری صاحب منتخب کریں', border: OutlineInputBorder(), isDense: true),
                  items: kReciters.map((r) => DropdownMenuItem(value: r.id, child: Text('${r.arabicName} (${r.name})', overflow: TextOverflow.ellipsis))).toList(),
                  onChanged: (val) {
                    if (val == null) return;
                    appState.updateSettings(s.copyWith(reciterId: val));
                    audio.setReciter(val);
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: s.arabicFontFamily,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'عربی رسم الخط (Arabic Font)', border: OutlineInputBorder(), isDense: true),
                  items: const [
                    DropdownMenuItem(value: 'amiri', child: Text('امیری (Amiri — کلاسک)')),
                    DropdownMenuItem(value: 'amiriQuran', child: Text('قرآنی قلم (Amiri Quran)')),
                    DropdownMenuItem(value: 'scheherazade', child: Text('شہرزاد (Scheherazade New)')),
                    DropdownMenuItem(value: 'naskh', child: Text('نسخ (Noto Naskh Arabic)')),
                    DropdownMenuItem(value: 'lateef', child: Text('لطیف / انڈوپاک (Lateef)')),
                  ],
                  onChanged: (val) {
                    if (val == null) return;
                    appState.updateSettings(s.copyWith(arabicFontFamily: val));
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: s.translationMode,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'ترجمہ', border: OutlineInputBorder(), isDense: true),
                  items: const [
                    DropdownMenuItem(value: 'ur', child: Text('اردو ترجمہ (فتح محمد جالندھری)')),
                    DropdownMenuItem(value: 'en', child: Text('English (Sahih International)')),
                    DropdownMenuItem(value: 'none', child: Text('صرف عربی (بغیر ترجمہ)')),
                  ],
                  onChanged: (val) {
                    if (val == null) return;
                    appState.updateSettings(s.copyWith(translationMode: val));
                  },
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('عربی فونٹ سائز', style: TextStyle(fontWeight: FontWeight.w700)),
                    Text('${s.arabicFontSize.round()} px', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.emeraldDeep)),
                  ],
                ),
                Slider(
                  min: 20,
                  max: 40,
                  divisions: 10,
                  value: s.arabicFontSize,
                  onChanged: (v) => appState.updateSettings(s.copyWith(arabicFontSize: v)),
                ),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('قرآن مجید تجوید کے رنگین قواعد', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  value: s.tajweedColors,
                  onChanged: (v) => appState.updateSettings(s.copyWith(tajweedColors: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('قرآن پڑھتے وقت موبائل کی لائٹ آن رکھیں', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  value: s.keepScreenAwake,
                  onChanged: (v) => appState.updateSettings(s.copyWith(keepScreenAwake: v)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ThemeSubPage extends StatelessWidget {
  const _ThemeSubPage();

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final s = appState.settings;
    final currentColor = Color(s.accentColorValue);
    final hsl = HSLColor.fromColor(currentColor);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        // 1. Light / Sepia / Dark Mode
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('بیک گراؤنڈ موڈ منتخب کریں',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
                const SizedBox(height: 12),
                SegmentedButton<AppThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: AppThemeMode.light,
                      label: Text('روشن'),
                      icon: Icon(Icons.light_mode_rounded, size: 16),
                    ),
                    ButtonSegment(
                      value: AppThemeMode.sepia,
                      label: Text('کاغذی'),
                      icon: Icon(Icons.auto_stories_rounded, size: 16),
                    ),
                    ButtonSegment(
                      value: AppThemeMode.dark,
                      label: Text('ڈارک'),
                      icon: Icon(Icons.dark_mode_rounded, size: 16),
                    ),
                  ],
                  selected: {s.themeMode},
                  onSelectionChanged: (sel) =>
                      appState.updateSettings(s.copyWith(themeMode: sel.first)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 2. Curated Luxury Islamic Color Palettes
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('ایپ کا شاہی رنگ منتخب کریں',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
                const SizedBox(height: 4),
                Text('ایک کلک میں پوری ایپ کا کلر کمبی نیشن تبدیل کریں',
                    style: TextStyle(
                        fontSize: 11.5,
                        color: Theme.of(context).colorScheme.onSurfaceVariant)),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 12,
                  children: kThemeColorPresets.map((preset) {
                    final selected = s.accentColorValue == preset.color.toARGB32();
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => appState.updateSettings(
                        s.copyWith(accentColorValue: preset.color.toARGB32()),
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: 76,
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                        decoration: BoxDecoration(
                          color: selected
                              ? preset.color.withValues(alpha: 0.14)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? preset.color
                                : Theme.of(context).colorScheme.outline,
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppTheme.lighten(preset.color, 0.12),
                                    preset.color,
                                  ],
                                ),
                                border: Border.all(
                                  color: AppColors.gold,
                                  width: selected ? 2.2 : 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: preset.color.withValues(alpha: 0.35),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: selected
                                  ? const Icon(Icons.check_rounded,
                                      color: Colors.white, size: 19)
                                  : null,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              preset.nameUr,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight:
                                    selected ? FontWeight.w900 : FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 3. Custom User Color Creator (Any Color!)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: currentColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.gold, width: 1.8),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('اپنی مرضی کا کسٹم رنگ بنائیں',
                              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                          Text('سلائیڈر گھما کر کوئی بھی پسندیدہ رنگ سیٹ کریں',
                              style: TextStyle(fontSize: 11)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text('رنگ (Hue)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: currentColor,
                    thumbColor: currentColor,
                  ),
                  child: Slider(
                    min: 0,
                    max: 359,
                    value: hsl.hue.clamp(0, 359),
                    onChanged: (h) {
                      final next = hsl
                          .withHue(h)
                          .withSaturation(hsl.saturation.clamp(0.45, 0.90))
                          .withLightness(hsl.lightness.clamp(0.22, 0.45))
                          .toColor();
                      appState.updateSettings(
                        s.copyWith(accentColorValue: next.toARGB32()),
                      );
                    },
                  ),
                ),
                const Text('گہرائی (Brightness)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: currentColor,
                    thumbColor: currentColor,
                  ),
                  child: Slider(
                    min: 0.18,
                    max: 0.48,
                    value: hsl.lightness.clamp(0.18, 0.48),
                    onChanged: (l) {
                      final next = hsl
                          .withLightness(l)
                          .withSaturation(hsl.saturation.clamp(0.40, 0.92))
                          .toColor();
                      appState.updateSettings(
                        s.copyWith(accentColorValue: next.toARGB32()),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PrayerMethodSubPage extends StatelessWidget {
  const _PrayerMethodSubPage();
  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final s = appState.settings;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('عصر کا فقہی مسلک', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'Hanafi', label: Text('حنفی (Hanafi)')),
                  ButtonSegment(value: 'Standard', label: Text('شافعی / مالکی / حنبلی')),
                ],
                selected: {s.asrMethod},
                onSelectionChanged: (sel) => appState.updateSettings(s.copyWith(asrMethod: sel.first)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FocusModeSettingsSubPage extends StatelessWidget {
  const _FocusModeSettingsSubPage();

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'خشوع / فوکس موڈ (Focus Mode Settings)',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                ),
                const SizedBox(height: 4),
                const Text(
                  'تلاوتِ قرآن اور تسبیح کے دوران تمام بارز اور آئیکنز کو ہٹا کر پرسکون فل اسکرین موڈ فعال کریں۔',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const Divider(height: 20),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'مووایبل فوکس بٹن دکھائیں (Show Floating Button)',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  subtitle: const Text(
                    'اسکرین کے کنارے پر چپکنے والا 44px گلاس بٹن',
                    style: TextStyle(fontSize: 11.5),
                  ),
                  value: appState.focusButtonVisible,
                  onChanged: (v) => appState.setFocusButtonVisible(v),
                ),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'اسکرین ٹیپ سے بارز ٹوگل کریں (Tap Screen to Toggle)',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  subtitle: const Text(
                    'قرآن پڑھتے وقت اسکرین پر ایک ٹیپ سے فوکس موڈ آن/آف کریں',
                    style: TextStyle(fontSize: 11.5),
                  ),
                  value: appState.focusTapToToggle,
                  onChanged: (v) => appState.setFocusTapToToggle(v),
                ),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'فوکس موڈ میں آیات کے آئیکنز چھپائیں',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  subtitle: const Text(
                    'بُک مارک، پسندیدہ، کاپی اور پلے بٹن خودکار چھپ جائیں گے',
                    style: TextStyle(fontSize: 11.5),
                  ),
                  value: appState.focusHideAyahActions,
                  onChanged: (v) => appState.setFocusHideAyahActions(v),
                ),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'بٹن کی پوزیشن یاد رکھیں (Remember Position)',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  subtitle: const Text(
                    'بٹن کا دایاں/بایاں کنارہ اور اونچائی محفوظ رکھیں',
                    style: TextStyle(fontSize: 11.5),
                  ),
                  value: appState.focusRememberPosition,
                  onChanged: (v) => appState.setFocusRememberPosition(v),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    await appState.resetFocusButtonPosition();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('فوکس بٹن کی پوزیشن ری سیٹ ہو گئی'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.restart_alt_rounded, size: 18),
                  label: const Text('بٹن کی پوزیشن ری سیٹ کریں'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DuaDataSubPage extends StatelessWidget {
  const _DuaDataSubPage();
  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('دعا کی درخواست ڈیٹا (خودکار 7 دن بعد کلین اپ)',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 6),
              Text(
                'اس وقت محفوظ حقیقی دعائیں: ${appState.communityDuas.length}\n1 ہفتے (7 دن) سے پرانی دعائیں خودکار طور پر صاف ہو جاتی ہیں۔',
                style: const TextStyle(fontSize: 12.5),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                onPressed: appState.communityDuas.isEmpty
                    ? null
                    : () {
                        appState.clearAllCommunityDuas();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تمام پرانی دعائیں صاف کر دی گئیں'), behavior: SnackBarBehavior.floating),
                        );
                      },
                icon: const Icon(Icons.delete_sweep_rounded),
                label: const Text('تمام محفوظ دعائیں ابھی صاف کریں'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
