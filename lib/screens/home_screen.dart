import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import '../data/expanded_islamic_data.dart';
import '../services/app_state.dart';
import '../services/location_service.dart';
import '../services/prayer_time_service.dart';
import '../theme/app_theme.dart';
import '../widgets/luxury_ui.dart';
import '../widgets/speedometer_gauge.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Timer _clockTimer;
  DateTime _now = DateTime.now();
  bool _detectingLoc = false;

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoDetectOnce());
  }

  Future<void> _autoDetectOnce() async {
    if (!mounted) return;
    final appState = context.read<AppState>();
    if (appState.settings.cityName == 'Lahore, Pakistan') {
      await _refreshLocation();
    }
  }

  Future<void> _refreshLocation() async {
    if (_detectingLoc || !mounted) return;
    setState(() => _detectingLoc = true);
    final loc = await LocationService.detectAutoLocation();
    if (mounted) {
      setState(() => _detectingLoc = false);
      if (loc != null) {
        final appState = context.read<AppState>();
        appState.updateSettings(appState.settings.copyWith(
          cityName: loc.city,
          latitude: loc.lat,
          longitude: loc.lon,
        ));
      }
    }
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final settings = appState.settings;
    final accent = Color(settings.accentColorValue);
    final accentDark = AppTheme.darken(accent, 0.16);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final prayers = PrayerTimeService.calculateForDate(
      _now,
      latitude: settings.latitude,
      longitude: settings.longitude,
      asrMethod: settings.asrMethod,
    );
    final nextInfo = PrayerTimeService.getNextPrayer(prayers, _now);
    final hijri = PrayerTimeService.formatHijriApprox(_now);
    final greg = DateFormat('EEE, d MMM yyyy').format(_now);
    final dayIdx = _now.difference(DateTime(2025, 1, 1)).inDays.abs();
    final dailyAyah = kHundredAyahs[dayIdx % kHundredAyahs.length];
    final lastRead = appState.lastRead;

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 14, 16, bottomInset + 100),
      physics: const BouncingScrollPhysics(),
      children: [
        // 1. ROYAL ARCHITECTURAL HERO CARD (with Islamic Geometric Star Pattern)
        StaggeredFadeSlide(
          index: 0,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [accent, accentDark],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.32),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.55),
                  width: 1.3,
                ),
              ),
              child: CustomPaint(
                painter: IslamicPatternPainter(
                  color: Colors.white.withValues(alpha: 0.07),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hijri,
                                  style: AppTheme.urduStyle(
                                    fontSize: 13.5,
                                    color: AppColors.goldLight,
                                    fontWeight: FontWeight.w700,
                                    height: 1.4,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 3),
                                InkWell(
                                  onTap: _refreshLocation,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _detectingLoc
                                            ? Icons.sync_rounded
                                            : Icons.location_on_rounded,
                                        size: 14,
                                        color: AppColors.goldLight,
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          '$greg • ${settings.cityName}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  DateFormat('hh:mm:ss a').format(_now),
                                  textDirection: TextDirection.ltr,
                                  style: const TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 11, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.gold.withValues(alpha: 0.6),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  settings.notificationsEnabled
                                      ? Icons.notifications_active_rounded
                                      : Icons.notifications_off_rounded,
                                  size: 15,
                                  color: settings.notificationsEnabled
                                      ? AppColors.goldLight
                                      : Colors.redAccent.shade100,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  settings.notificationsEnabled ? 'اذان آن' : 'اذان بند',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'اگلی نماز',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.goldLight,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${nextInfo.next.nameUr}  •  ${DateFormat.jm().format(nextInfo.next.time)}',
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFFDE68A), AppColors.gold],
                                ),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'باقی وقت',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: accentDark,
                                    ),
                                  ),
                                  Text(
                                    _formatDuration(nextInfo.remaining),
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: accentDark,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures()
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // 2. DUAL SPEEDOMETER ENGAGEMENT CARD (Animated & High-Contrast)
        StaggeredFadeSlide(
          index: 1,
          child: Builder(
            builder: (_) {
              final qMins = appState.quranMinutesThisWeek;
              final qHours = qMins ~/ 60;
              final qRemMins = qMins % 60;
              final qProgress = (qMins / 180.0).clamp(0.08, 1.0);

              int todayPrayed = 0;
              for (final k in const ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha']) {
                if (appState.getPrayerStatus(_now, k) == true) todayPrayed++;
              }
              final monthStats =
                  appState.getMonthPrayerStats(_now.year, _now.month);
              final namazProg = (todayPrayed / 5.0).clamp(0.0, 1.0);

              return Card(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: AnimatedTapScale(
                          onTap: () => appState.setTab(1),
                          child: SpeedometerGauge(
                            progress: qProgress,
                            topLabel: 'قرآن مجید پروگریس',
                            centerValue: '${qHours}h ${qRemMins}m',
                            centerSub: 'اس ہفتے تلاوت',
                            bottomLabel:
                                'کل وقت: ${appState.quranMinutesLifetime} منٹ',
                          ),
                        ),
                      ),
                      Container(width: 1, height: 112, color: cs.outline),
                      Expanded(
                        child: AnimatedTapScale(
                          onTap: () => appState.setTab(3),
                          child: SpeedometerGauge(
                            progress: namazProg,
                            topLabel: 'آج کی نماز پروگریس',
                            centerValue: '$todayPrayed / 5',
                            centerSub: '${(namazProg * 100).round()}% مکمل',
                            bottomLabel:
                                'اس ماہ ادا: ${monthStats.prayed} نمازیں',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 16),

        // 3. LUXURY 3x2 QUICK ACCESS CERAMIC TILES (Zero clutter, crisp bold labels!)
        StaggeredFadeSlide(
          index: 2,
          child: GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 11,
            crossAxisSpacing: 11,
            childAspectRatio: 0.96,
            children: [
              _LuxuryHomeTile(
                label: 'قرآن مجید',
                assetPath: 'assets/icons/icon_quran.jpg',
                accent: accent,
                onTap: () => appState.setTab(1),
              ),
              _LuxuryHomeTile(
                label: '۳۰ پارے',
                assetPath: 'assets/icons/icon_sipara.png',
                accent: accent,
                onTap: () => appState.setTab(2),
              ),
              _LuxuryHomeTile(
                label: 'نماز و کیلنڈر',
                assetPath: 'assets/icons/icon_mosque.jpg',
                accent: accent,
                onTap: () => appState.setTab(3),
              ),
              _LuxuryHomeTile(
                label: 'قبلہ و کعبہ',
                assetPath: 'assets/icons/icon_qibla.jpg',
                accent: accent,
                onTap: () => appState.setTab(4),
              ),
              _LuxuryHomeTile(
                label: 'تسبیح کاؤنٹر',
                assetPath: 'assets/icons/icon_tasbeeh.png',
                accent: accent,
                onTap: () => appState.setTab(4),
              ),
              _LuxuryHomeTile(
                label: 'دعائیں و مزید',
                assetPath: 'assets/icons/icon_dua.png',
                accent: accent,
                onTap: () => appState.setTab(4),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // 4. CONTINUE READING LUXURY BANNER
        StaggeredFadeSlide(
          index: 3,
          child: AnimatedTapScale(
            onTap: () => appState.openSurahAyah(
              lastRead.surahNumber,
              ayahNumber: lastRead.ayahNumber,
            ),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.mushafPaper,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.65),
                  width: 1.3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.gold, width: 1.3),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Image.asset('assets/icons/icon_quran.jpg',
                          fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'آخری تلاوت جاری رکھیں',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: isDark ? AppColors.goldLight : accent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'سورۃ ${lastRead.surahName} • آیت ${lastRead.ayahNumber}',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w900,
                            color: cs.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'پارہ ${lastRead.juzNumber}',
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [accent, accentDark],
                      ),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: AppColors.gold, width: 1),
                    ),
                    child: const Text(
                      'پڑھیں',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // 5. ILLUMINATED FLORAL MUSHAF DAILY AYAH CARD
        StaggeredFadeSlide(
          index: 4,
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.mushafPaper,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.08),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: CustomPaint(
              painter: FloralOrnamentPainter(accentColor: accent),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(26, 22, 26, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome_rounded,
                            size: 18, color: AppColors.gold),
                        const SizedBox(width: 6),
                        Text(
                          'آج کی منتخب آیت',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                            color: isDark ? AppColors.goldLight : accent,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            dailyAyah.reference,
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? AppColors.goldLight : accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      dailyAyah.arabic,
                      textAlign: TextAlign.center,
                      style: AppTheme.arabicStyle(
                        fontSize: 25,
                        color: isDark ? Colors.white : AppColors.mushafInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      dailyAyah.urdu,
                      textAlign: TextAlign.center,
                      style: AppTheme.urduStyle(
                        fontSize: 14.5,
                        color: cs.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.center,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 8),
                        ),
                        onPressed: () => appState.openSurahAyah(
                          dailyAyah.surahNumber,
                          ayahNumber: dailyAyah.ayahNumber,
                        ),
                        icon: const Icon(Icons.menu_book_rounded, size: 16),
                        label: const Text('قرآن میں کھولیں'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LuxuryHomeTile extends StatelessWidget {
  final String label;
  final String assetPath;
  final Color accent;
  final VoidCallback onTap;

  const _LuxuryHomeTile({
    required this.label,
    required this.assetPath,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;

    return AnimatedTapScale(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: accent.withValues(alpha: isDark ? 0.35 : 0.18),
            width: 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: isDark ? 0.15 : 0.09),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 54,
              height: 54,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.gold.withValues(alpha: 0.6),
                    accent.withValues(alpha: 0.35),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.18),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(assetPath, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
                color: cs.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
