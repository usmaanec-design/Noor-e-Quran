import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../services/location_service.dart';
import '../services/prayer_time_service.dart';
import '../theme/app_theme.dart';
import '../widgets/namaz_calendar_card.dart';

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  late Timer _timer;
  DateTime _now = DateTime.now();
  bool _isDetecting = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _detectLocation() async {
    setState(() => _isDetecting = true);
    final loc = await LocationService.detectAutoLocation();
    if (!mounted) return;
    setState(() => _isDetecting = false);
    if (loc != null) {
      final appState = context.read<AppState>();
      appState.updateSettings(appState.settings.copyWith(
        cityName: loc.city,
        latitude: loc.lat,
        longitude: loc.lon,
      ));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('لوکیشن اپڈیٹ ہو گئی: ${loc.city}'), behavior: SnackBarBehavior.floating),
      );
    }
  }

  void _openCityPicker(BuildContext context) {
    final appState = context.read<AppState>();
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: kPopularCities.length,
        separatorBuilder: (_, __) => const Divider(),
        itemBuilder: (_, i) {
          final c = kPopularCities[i];
          return ListTile(
            leading: const Icon(Icons.location_city_rounded, color: AppColors.emeraldDeep),
            title: Text(c.nameUr, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(c.name),
            onTap: () {
              appState.updateSettings(appState.settings.copyWith(
                cityName: c.name,
                latitude: c.lat,
                longitude: c.lon,
              ));
              Navigator.pop(ctx);
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final settings = appState.settings;
    final cs = Theme.of(context).colorScheme;
    final prayers = PrayerTimeService.calculateForDate(
      _now,
      latitude: settings.latitude,
      longitude: settings.longitude,
      asrMethod: settings.asrMethod,
    );
    final nextInfo = PrayerTimeService.getNextPrayer(prayers, _now);
    final monthStats = appState.getMonthPrayerStats(_now.year, _now.month);
    final yearStats = appState.getYearPrayerStats(_now.year);

    final monthPct = monthStats.totalPossible > 0
        ? (monthStats.prayed / monthStats.totalPossible).clamp(0.0, 1.0)
        : 0.0;
    final yearPct = yearStats.totalPossible > 0
        ? (yearStats.prayed / yearStats.totalPossible).clamp(0.0, 1.0)
        : 0.0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      physics: const BouncingScrollPhysics(),
      children: [
        // Hero Banner with Live Clock & Location Controls
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.emeraldDeep, AppColors.emeraldMid],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _openCityPicker(context),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on_rounded, color: AppColors.gold, size: 16),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              settings.cityName,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12.5),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Icon(Icons.arrow_drop_down_rounded, color: Colors.white70),
                        ],
                      ),
                    ),
                  ),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.14),
                      foregroundColor: AppColors.gold,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      minimumSize: Size.zero,
                    ),
                    onPressed: _isDetecting ? null : _detectLocation,
                    icon: Icon(_isDetecting ? Icons.sync_rounded : Icons.my_location_rounded, size: 14),
                    label: Text(_isDetecting ? '...' : 'آٹو لوکیشن', style: const TextStyle(fontSize: 11)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('hh:mm:ss a').format(_now),
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'اگلی نماز: ${nextInfo.next.nameUr} • ${DateFormat.jm().format(nextInfo.next.time)}',
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      settings.adhanLength == 'half' ? 'آدھی اذان' : 'مکمل اذان',
                      style: const TextStyle(
                        color: AppColors.emeraldDeep,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Today's Prayer Times + Direct "پڑھ لی ✅ / نہیں ❌" History Logging + Azan Switch
        Card(
          child: Column(
            children: List.generate(prayers.length, (i) {
              final p = prayers[i];
              final isNext = p.key == nextInfo.next.key;
              final isAlarmOn = settings.notificationsEnabled &&
                  (settings.prayerAlarms[p.key] ?? true);
              final status = appState.getPrayerStatus(_now, p.key);

              return Column(
                children: [
                  if (i > 0) const Divider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isNext
                                  ? [AppColors.gold, const Color(0xFFB45309)]
                                  : [AppColors.emeraldDeep, const Color(0xFF0F766E)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            p.isFard ? Icons.mosque_rounded : Icons.wb_sunny_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${p.nameUr}  (${p.nameAr})',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                  color: isNext ? cs.primary : cs.onSurface,
                                ),
                              ),
                              Text(
                                DateFormat.jm().format(p.time),
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  color: isNext ? AppColors.gold : cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (p.isFard) ...[
                          // Quick Yes / No Prayer History Buttons
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => appState.setPrayerStatus(_now, p.key, true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                              decoration: BoxDecoration(
                                color: status == true
                                    ? const Color(0xFF059669)
                                    : const Color(0xFF059669).withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'پڑھ لی',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: status == true ? Colors.white : const Color(0xFF059669),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => appState.setPrayerStatus(_now, p.key, false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                              decoration: BoxDecoration(
                                color: status == false
                                    ? Colors.redAccent
                                    : Colors.redAccent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'نہیں',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: status == false ? Colors.white : Colors.redAccent,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              isAlarmOn
                                  ? Icons.notifications_active_rounded
                                  : Icons.notifications_off_rounded,
                              color: isAlarmOn ? const Color(0xFF059669) : Colors.grey,
                              size: 20,
                            ),
                            onPressed: () {
                              final nextMap = Map<String, bool>.from(settings.prayerAlarms);
                              nextMap[p.key] = !isAlarmOn;
                              appState.updateSettings(
                                settings.copyWith(
                                  notificationsEnabled: !isAlarmOn ? true : settings.notificationsEnabled,
                                  prayerAlarms: nextMap,
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),
        ),

        const SizedBox(height: 16),

        // Interactive Monthly Color-Coded Namaz Calendar (Green = 5/5 Prayed!)
        const NamazCalendarCard(),

        const SizedBox(height: 16),

        // Monthly & Yearly Namaz History Dashboard
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.bar_chart_rounded, color: AppColors.emeraldDeep, size: 20),
                    SizedBox(width: 6),
                    Text(
                      'نماز کی ماہانہ اور سالانہ ہسٹری',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _HistoryProgressRow(
                  label: 'اس ماہ کی نمازیں (${DateFormat.MMMM().format(_now)})',
                  prayed: monthStats.prayed,
                  missed: monthStats.missed,
                  progress: monthPct,
                  color: const Color(0xFF059669),
                ),
                const SizedBox(height: 14),
                _HistoryProgressRow(
                  label: 'سال ${_now.year} کی مجموعی نمازیں',
                  prayed: yearStats.prayed,
                  missed: yearStats.missed,
                  progress: yearPct,
                  color: AppColors.gold,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HistoryProgressRow extends StatelessWidget {
  final String label;
  final int prayed;
  final int missed;
  final double progress;
  final Color color;

  const _HistoryProgressRow({
    required this.label,
    required this.prayed,
    required this.missed,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
            ),
            Text(
              'ادا: $prayed  •  قضا: $missed',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: color),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            color: color,
            backgroundColor: color.withValues(alpha: 0.15),
          ),
        ),
      ],
    );
  }
}
