import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../data/expanded_islamic_data.dart';
import '../data/islamic_content_data.dart';
import '../data/quran_metadata.dart';
import '../models/quran_models.dart';
import '../services/app_state.dart';
import '../services/audio_player_service.dart';
import '../services/quran_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_daily_ayah_card.dart';
import '../widgets/luxury_ui.dart';
import '../widgets/tajweed_text.dart';
import 'qibla_compass_screen.dart';
import 'settings_screen.dart';
import 'tasbeeh_counter_screen.dart';

class MoreHubScreen extends StatelessWidget {
  const MoreHubScreen({super.key});

  void _push(BuildContext context, String title, Widget body) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: Text(title,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          ),
          body: body,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dayIdx = DateTime.now().difference(DateTime(2025, 1, 1)).inDays.abs();
    final naseehat = kFiftyNaseehats[dayIdx % kFiftyNaseehats.length];
    final cs = Theme.of(context).colorScheme;
    final accent = Color(context.watch<AppState>().settings.accentColorValue);
    final accentDark = AppTheme.darken(accent, 0.16);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final items = <({
      String title,
      String sub,
      String asset,
      VoidCallback onTap
    })>[
      (
        title: '۴۰ احادیث مبارکہ',
        sub: 'صحیح بخاری و مسلم',
        asset: 'assets/icons/icon_hadith.png',
        onTap: () => _push(context, '۴۰ احادیث مبارکہ', const _HadithView()),
      ),
      (
        title: '۱۰۰ مسنون دعائیں',
        sub: 'روزمرہ کی مستند دعائیں',
        asset: 'assets/icons/icon_dua.png',
        onTap: () => _push(context, '۱۰۰ مسنون دعائیں', const _DuasView()),
      ),
      (
        title: 'تسبیح کاؤنٹر',
        sub: 'دل کی تسبیح، دانوں والی و ڈیجیٹل',
        asset: 'assets/icons/icon_tasbeeh.png',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const TasbeehCounterScreen()),
        ),
      ),
      (
        title: 'اسماء اللہ و نبی ﷺ',
        sub: 'سوائپ اینیمیٹڈ کارڈز',
        asset: 'assets/icons/icon_names.png',
        onTap: () => _push(context, 'اسماء الحسنیٰ و اسماء النبی ﷺ', const _SwipeNamesView()),
      ),
      (
        title: 'منزل (مکمل سپارہ)',
        sub: 'حفاظتی آیات مع ترجمہ',
        asset: 'assets/icons/icon_manzil.png',
        onTap: () => _push(context, 'منزل (مکمل قرآنی سپارہ)', const _FullManzilView()),
      ),
      (
        title: '۱۰۰ منتخب آیات',
        sub: 'قرآنی آیات مع ترجمہ',
        asset: 'assets/icons/icon_quran.jpg',
        onTap: () => _push(context, '۱۰۰ منتخب قرآنی آیات', const _HundredAyahsView()),
      ),
      (
        title: 'قبلہ رخ کمپاس',
        sub: 'ریئل ٹائم GPS اور میگنیٹومیٹر کمپاس',
        asset: 'assets/icons/icon_qibla.jpg',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const QiblaCompassScreen()),
        ),
      ),
      (
        title: '۶ کلمے',
        sub: 'عربی و اردو ترجمہ',
        asset: 'assets/icons/icon_kalimas.png',
        onTap: () => _push(context, 'چھ کلمے', const _KalimasView()),
      ),
      (
        title: 'آف لائن مکمل قرآن',
        sub: 'تمام ۱۱۴ سورتیں ڈاؤنلوڈ',
        asset: 'assets/icons/icon_offline.png',
        onTap: () => _push(context, 'آف لائن مکمل قرآن مینیجر', const _OfflineQuranView()),
      ),
      (
        title: 'دعا کی درخواست 🤲',
        sub: 'عثمان کی دعا و آمین وال',
        asset: 'assets/icons/icon_dua_req.png',
        onTap: () => _push(context, 'دعا کی درخواست اور آمین', const _DuaRequestView()),
      ),
      (
        title: '۵۰ روزانہ نصیحتیں',
        sub: 'ہر روز ایک نئی نصیحت',
        asset: 'assets/icons/icon_naseehat.png',
        onTap: () => _push(context, '۵۰ اسلامی نصیحتیں', const _FiftyNaseehatView()),
      ),
      (
        title: 'زکوٰۃ کیلکولیٹر',
        sub: 'PKR نصاب و حساب',
        asset: 'assets/icons/icon_zakat.png',
        onTap: () => _push(context, 'زکوٰۃ کیلکولیٹر', const _ZakatView()),
      ),
      (
        title: 'ایپ شیئر کریں',
        sub: 'شیئر کریں اور ثواب کمائیں',
        asset: 'assets/icons/icon_contact.png',
        onTap: () => _push(
          context,
          'ایپ شیئر کریں اور ثواب کمائیں',
          ListView(
            padding: const EdgeInsets.all(18),
            children: [
              ShareAppSawabCard(accent: accent),
            ],
          ),
        ),
      ),
      (
        title: 'ہماری اصلاح و رابطہ',
        sub: 'واٹس ایپ، ای میل و ویب سائٹ',
        asset: 'assets/icons/icon_contact.png',
        onTap: () => _push(context, 'ہماری اصلاح اور رابطہ', const _CorrectionContactView()),
      ),
      (
        title: 'ترتیبات (Settings)',
        sub: 'اذان، تھیم، فونٹس، قاری',
        asset: 'assets/icons/icon_settings.png',
        onTap: () => _push(context, 'ترتیبات (Settings)', const SettingsScreen()),
      ),
    ];

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 100),
      physics: const BouncingScrollPhysics(),
      children: [
        // Daily Rotating Naseehat Card (1 of 50) with Islamic Geometric Pattern
        AnimatedTapScale(
          onTap: () => _push(context, '۵۰ اسلامی نصیحتیں', const _FiftyNaseehatView()),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [accent, accentDark],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.6), width: 1.3),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.28),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: CustomPaint(
                painter: IslamicPatternPainter(color: Colors.white.withValues(alpha: 0.07)),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.lightbulb_rounded, color: AppColors.goldLight, size: 19),
                          const SizedBox(width: 6),
                          Text(
                            'آج کی نصیحت (${(dayIdx % kFiftyNaseehats.length) + 1} / 50)',
                            style: const TextStyle(
                              color: AppColors.goldLight,
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        naseehat,
                        style: AppTheme.urduStyle(fontSize: 14, color: Colors.white, height: 1.75),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.18,
          ),
          itemBuilder: (ctx, i) {
            final it = items[i];
            return StaggeredFadeSlide(
              index: i,
              child: AnimatedTapScale(
                onTap: it.onTap,
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: accent.withValues(alpha: isDark ? 0.35 : 0.18),
                      width: 1.15,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: isDark ? 0.15 : 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(17),
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.gold.withValues(alpha: 0.65),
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
                              borderRadius: BorderRadius.circular(15),
                              child: Image.asset(it.asset, fit: BoxFit.cover),
                            ),
                          ),
                          Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 14,
                            color: accent.withValues(alpha: 0.55),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            it.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 13.5,
                              color: cs.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            it.sub,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

// 1. 40 Authentic Hadiths View
class _HadithView extends StatefulWidget {
  const _HadithView();
  @override
  State<_HadithView> createState() => _HadithViewState();
}

class _HadithViewState extends State<_HadithView> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final list = _q.trim().isEmpty
        ? kFortyHadiths
        : kFortyHadiths
            .where((h) => h.titleUr.contains(_q) || h.urdu.contains(_q) || h.arabic.contains(_q))
            .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: TextField(
            onChanged: (v) => setState(() => _q = v),
            decoration: InputDecoration(
              hintText: 'حدیث تلاش کریں (کل ${kFortyHadiths.length} احادیث)...',
              prefixIcon: const Icon(Icons.search_rounded),
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final h = list[i];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 13,
                            backgroundColor: AppColors.emeraldDeep,
                            child: Text('${i + 1}',
                                style: const TextStyle(color: AppColors.gold, fontSize: 11, fontWeight: FontWeight.w800)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(h.titleUr,
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: cs.primary)),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.emeraldLight.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(h.grade,
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.emeraldDeep)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(h.arabic, textAlign: TextAlign.right, style: AppTheme.arabicStyle(fontSize: 20, color: cs.onSurface)),
                      const SizedBox(height: 8),
                      Text(h.urdu, textAlign: TextAlign.right, style: AppTheme.urduStyle(fontSize: 14, color: cs.onSurfaceVariant)),
                      const SizedBox(height: 8),
                      Text(h.source, style: TextStyle(fontSize: 11, color: cs.primary, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// 2. 100 Masnoon Duas View
class _DuasView extends StatefulWidget {
  const _DuasView();
  @override
  State<_DuasView> createState() => _DuasViewState();
}

class _DuasViewState extends State<_DuasView> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final list = _q.trim().isEmpty
        ? kHundredMasnoonDuas
        : kHundredMasnoonDuas
            .where((d) =>
                d.titleUr.contains(_q) ||
                d.categoryUr.contains(_q) ||
                d.urdu.contains(_q))
            .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: TextField(
            onChanged: (v) => setState(() => _q = v),
            decoration: InputDecoration(
              hintText: 'مسنون دعا تلاش کریں (100 دعائیں)...',
              prefixIcon: const Icon(Icons.search_rounded),
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final d = list[i];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.gold.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text('${i + 1}. ${d.categoryUr}',
                                style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text(d.titleUr,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13))),
                          IconButton(
                            icon: const Icon(Icons.copy_rounded, size: 18, color: Color(0xFF0284C7)),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: '${d.arabic}\n${d.urdu}'));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('دعا کاپی ہو گئی'), behavior: SnackBarBehavior.floating),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(d.arabic, textAlign: TextAlign.right, style: AppTheme.arabicStyle(fontSize: 21, color: cs.onSurface)),
                      const SizedBox(height: 8),
                      Text(d.urdu, textAlign: TextAlign.right, style: AppTheme.urduStyle(fontSize: 14, color: cs.onSurfaceVariant)),
                      const SizedBox(height: 6),
                      Text(d.reference, style: TextStyle(fontSize: 11, color: cs.primary, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// 3. Tasbeeh Counter with Animated 3D Bead-String Theme + Digital Ring Theme!
class _TasbeehView extends StatefulWidget {
  const _TasbeehView();
  @override
  State<_TasbeehView> createState() => _TasbeehViewState();
}

class _TasbeehViewState extends State<_TasbeehView> {
  bool _beadTheme = true; // Default: دانوں والی تسبیح
  double _beadShift = 0.0;

  void _tapBead(AppState appState) {
    HapticFeedback.lightImpact();
    context.read<AudioPlayerService>().playTasbeehClick();
    appState.incrementTasbeeh();
    setState(() => _beadShift = _beadShift == 0.0 ? 1.0 : 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final dhikr = kDhikrPresets[appState.tasbeehDhikrIndex % kDhikrPresets.length];
    final progress = (appState.tasbeehCount / appState.tasbeehTarget).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        // Theme Switcher: دانوں والی تسبیح vs ڈیجیٹل
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: true, label: Text('دانوں والی تسبیح'), icon: Icon(Icons.grain_rounded, size: 16)),
            ButtonSegment(value: false, label: Text('ڈیجیٹل کاؤنٹر'), icon: Icon(Icons.donut_large_rounded, size: 16)),
          ],
          selected: {_beadTheme},
          onSelectionChanged: (sel) => setState(() => _beadTheme = sel.first),
        ),
        const SizedBox(height: 14),

        // Dhikr Selector Chips
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: kDhikrPresets.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) => ChoiceChip(
              label: Text(kDhikrPresets[i].arabic),
              selected: i == appState.tasbeehDhikrIndex,
              onSelected: (_) => appState.setTasbeehDhikr(i),
            ),
          ),
        ),
        const SizedBox(height: 16),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(dhikr.arabic,
                    textAlign: TextAlign.center,
                    style: AppTheme.arabicStyle(fontSize: 27, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('${dhikr.urdu} • ${dhikr.virtue}',
                    textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        if (_beadTheme) ...[
          // Realistic Shining Bead-String Tasbeeh (Tap or Drag!)
          GestureDetector(
            onTap: () => _tapBead(appState),
            onHorizontalDragEnd: (_) => _tapBead(appState),
            child: Container(
              height: 210,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF04241B), AppColors.emeraldDeep, Color(0xFF04241B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.65), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.emeraldDeep.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Golden Tasbeeh Thread
                  Container(
                    height: 4,
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Colors.transparent, AppColors.gold, Colors.transparent],
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  // Animated Sliding Glossy Beads
                  AnimatedPadding(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutBack,
                    padding: EdgeInsets.only(left: _beadShift == 1.0 ? 22 : 0, right: _beadShift == 0.0 ? 22 : 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(7, (idx) {
                        final isCenter = idx == 3;
                        final size = isCenter ? 56.0 : (idx == 2 || idx == 4) ? 44.0 : 34.0;
                        return Container(
                          width: size,
                          height: size,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              center: const Alignment(-0.35, -0.35),
                              colors: isCenter
                                  ? [const Color(0xFFFFF3C4), AppColors.gold, const Color(0xFF926C15)]
                                  : [const Color(0xFF34D399), const Color(0xFF059669), const Color(0xFF022C22)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.45),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: isCenter
                              ? Text(
                                  '${appState.tasbeehCount}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.emeraldDeep,
                                  ),
                                )
                              : null,
                        );
                      }),
                    ),
                  ),
                  Positioned(
                    bottom: 14,
                    child: Text(
                      'دانے گھمانے کے لیے ٹیپ یا سوائپ کریں • ${appState.tasbeehCount} / ${appState.tasbeehTarget}',
                      style: const TextStyle(
                        color: AppColors.goldSoft,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ] else ...[
          Center(
            child: GestureDetector(
              onTap: () => _tapBead(appState),
              child: Container(
                width: 205,
                height: 205,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppColors.emeraldDeep, Color(0xFF0F766E)],
                  ),
                  border: Border.all(color: AppColors.gold, width: 4),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 184,
                      height: 184,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 7,
                        color: AppColors.gold,
                        backgroundColor: Colors.white12,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${appState.tasbeehCount}',
                            style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w900, color: Colors.white)),
                        Text('ہدف: ${appState.tasbeehTarget}',
                            style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],

        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [33, 99, 100]
              .map((t) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: ChoiceChip(
                      label: Text('$t'),
                      selected: appState.tasbeehTarget == t,
                      onSelected: (_) => appState.setTasbeehTarget(t),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('کل تسبیحات: ${appState.tasbeehLifetime}',
                style: const TextStyle(fontWeight: FontWeight.w800)),
            TextButton.icon(
              onPressed: () => appState.resetTasbeeh(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('ری سیٹ'),
            ),
          ],
        ),
      ],
    );
  }
}

// 4. Swipeable Animated Cards for Names of Allah & Prophet Muhammad (SAW)
class _SwipeNamesView extends StatefulWidget {
  const _SwipeNamesView();
  @override
  State<_SwipeNamesView> createState() => _SwipeNamesViewState();
}

class _SwipeNamesViewState extends State<_SwipeNamesView> {
  final PageController _allahCtrl = PageController(viewportFraction: 0.84);
  final PageController _prophetCtrl = PageController(viewportFraction: 0.84);
  int _allahIdx = 0;
  int _prophetIdx = 0;

  @override
  void dispose() {
    _allahCtrl.dispose();
    _prophetCtrl.dispose();
    super.dispose();
  }

  Widget _buildSwipeDeck(List<SacredNameEntry> list, PageController ctrl, int currentIdx, ValueChanged<int> onChanged) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'انگلی سے اگلے نام کے لیے سوائپ کریں (${currentIdx + 1} / ${list.length})',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 330,
          child: PageView.builder(
            controller: ctrl,
            itemCount: list.length,
            onPageChanged: onChanged,
            itemBuilder: (ctx, i) {
              final item = list[i];
              final isActive = i == currentIdx;
              return AnimatedScale(
                scale: isActive ? 1.0 : 0.91,
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF064E3B), Color(0xFF0A6E58), Color(0xFF042A20)],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: AppColors.gold, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.emeraldDeep.withValues(alpha: 0.38),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
                        ),
                        child: Text(
                          'نمبر ${item.number}',
                          style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800, fontSize: 12),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        item.arabic,
                        textAlign: TextAlign.center,
                        style: AppTheme.arabicStyle(
                          fontSize: 44,
                          color: AppColors.gold,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        item.urdu,
                        textAlign: TextAlign.center,
                        style: AppTheme.urduStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.meaningUr,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.85)),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FilledButton.tonalIcon(
              onPressed: currentIdx > 0
                  ? () => ctrl.previousPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOut)
                  : null,
              icon: const Icon(Icons.chevron_right_rounded),
              label: const Text('پچھلا'),
            ),
            const SizedBox(width: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppColors.emeraldDeep, foregroundColor: AppColors.gold),
              onPressed: currentIdx < list.length - 1
                  ? () => ctrl.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOut)
                  : null,
              icon: const Icon(Icons.chevron_left_rounded),
              label: const Text('اگلا نام'),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'اسماء الحسنیٰ (اللہ کے نام)'),
              Tab(text: 'اسماء النبی ﷺ'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildSwipeDeck(kAllahNames, _allahCtrl, _allahIdx, (v) => setState(() => _allahIdx = v)),
                _buildSwipeDeck(kProphetNames, _prophetCtrl, _prophetIdx, (v) => setState(() => _prophetIdx = v)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// 5. Full Manzil like a Complete Sipara Reader!
class _FullManzilView extends StatefulWidget {
  const _FullManzilView();
  @override
  State<_FullManzilView> createState() => _FullManzilViewState();
}

class _FullManzilViewState extends State<_FullManzilView> {
  static const List<({int surah, int from, int to})> _ranges = [
    (surah: 1, from: 1, to: 7),
    (surah: 2, from: 1, to: 5),
    (surah: 2, from: 163, to: 163),
    (surah: 2, from: 255, to: 257),
    (surah: 2, from: 284, to: 286),
    (surah: 3, from: 18, to: 18),
    (surah: 3, from: 26, to: 27),
    (surah: 7, from: 54, to: 56),
    (surah: 17, from: 110, to: 111),
    (surah: 23, from: 115, to: 118),
    (surah: 37, from: 1, to: 11),
    (surah: 55, from: 33, to: 40),
    (surah: 59, from: 21, to: 24),
    (surah: 72, from: 1, to: 4),
    (surah: 109, from: 1, to: 6),
    (surah: 112, from: 1, to: 4),
    (surah: 113, from: 1, to: 5),
    (surah: 114, from: 1, to: 6),
  ];

  final List<({SurahMeta meta, Ayah ayah})> _verses = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadManzil();
  }

  Future<void> _loadManzil() async {
    final loaded = <({SurahMeta meta, Ayah ayah})>[];
    final uniqueSurahs = _ranges.map((r) => r.surah).toSet();
    final map = <int, List<Ayah>>{};
    for (final sNum in uniqueSurahs) {
      try {
        map[sNum] = await QuranApiService.fetchSurah(sNum);
      } catch (_) {}
    }
    for (final r in _ranges) {
      final list = map[r.surah];
      if (list == null) continue;
      final meta = getSurahMeta(r.surah);
      for (final a in list) {
        if (a.numberInSurah >= r.from && a.numberInSurah <= r.to) {
          loaded.add((meta: meta, ayah: a));
        }
      }
    }
    if (mounted) {
      setState(() {
        _verses.addAll(loaded);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppState>().settings;
    final audio = context.watch<AudioPlayerService>();
    final cs = Theme.of(context).colorScheme;

    if (_loading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('مکمل منزل سپارہ لوڈ ہو رہا ہے...'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 110),
      itemCount: _verses.length + 1,
      itemBuilder: (_, idx) {
        if (idx == 0) {
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.emeraldDeep, Color(0xFF0A6652)]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.gold),
            ),
            child: Column(
              children: [
                Text('مَنْزِلٌ (مکمل حفاظتی آیات)',
                    style: AppTheme.arabicStyle(fontSize: 24, color: AppColors.gold, fontWeight: FontWeight.w700, height: 1.4)),
                const SizedBox(height: 4),
                Text('کل ${_verses.length} قرآنی آیات • سپارے کی طرح مسلسل تلاوت کریں',
                    style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          );
        }
        final item = _verses[idx - 1];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: cs.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('سورۃ ${item.meta.nameAr} • آیت ${item.ayah.numberInSurah}',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: cs.primary)),
                    ),
                    const Spacer(),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.play_circle_fill_rounded, color: Color(0xFF059669)),
                      onPressed: () => audio.playAyah(item.meta.number, item.ayah.numberInSurah, reciterId: settings.reciterId),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TajweedText(
                  text: item.ayah.textArabic,
                  fontSize: settings.arabicFontSize,
                  baseColor: cs.onSurface,
                  enabled: settings.tajweedColors,
                  fontFamily: settings.arabicFontFamily,
                ),
                if (settings.translationMode != 'none') ...[
                  const SizedBox(height: 8),
                  const Divider(),
                  const SizedBox(height: 6),
                  Text(
                    item.ayah.translationUr,
                    textAlign: TextAlign.right,
                    style: AppTheme.urduStyle(fontSize: settings.translationFontSize, color: cs.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

// 6. 100 Selected Quran Ayahs View
class _HundredAyahsView extends StatelessWidget {
  const _HundredAyahsView();
  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();
    final cs = Theme.of(context).colorScheme;
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: kHundredAyahs.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        final a = kHundredAyahs[i];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: AppColors.emeraldDeep,
                      child: Text('${i + 1}', style: const TextStyle(color: AppColors.gold, fontSize: 10.5, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(a.reference, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: cs.primary))),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        appState.openSurahAyah(a.surahNumber, ayahNumber: a.ayahNumber);
                      },
                      child: const Text('کھولیں'),
                    ),
                  ],
                ),
                Text(a.arabic, textAlign: TextAlign.right, style: AppTheme.arabicStyle(fontSize: 22, color: cs.onSurface)),
                const SizedBox(height: 6),
                Text(a.urdu, textAlign: TextAlign.right, style: AppTheme.urduStyle(fontSize: 14, color: cs.onSurfaceVariant)),
              ],
            ),
          ),
        );
      },
    );
  }
}

// 7. 50 Daily Naseehats View
class _FiftyNaseehatView extends StatelessWidget {
  const _FiftyNaseehatView();
  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: kFiftyNaseehats.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) => Card(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: AppColors.emeraldDeep,
            child: Text('${i + 1}', style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800, fontSize: 12)),
          ),
          title: Text(kFiftyNaseehats[i], style: AppTheme.urduStyle(fontSize: 13.5, height: 1.7)),
        ),
      ),
    );
  }
}

// 8. Offline Full Quran Download Manager (All 114 Surahs Batch Download!)
class _OfflineQuranView extends StatefulWidget {
  const _OfflineQuranView();
  @override
  State<_OfflineQuranView> createState() => _OfflineQuranViewState();
}

class _OfflineQuranViewState extends State<_OfflineQuranView> {
  int? _downloadingSurah;
  bool _isBatchDownloading = false;
  bool _cancelBatch = false;

  Future<void> _downloadSurah(int surahNum) async {
    setState(() => _downloadingSurah = surahNum);
    try {
      await QuranApiService.fetchSurah(surahNum);
      if (mounted) await context.read<AppState>().markSurahDownloaded(surahNum);
    } catch (_) {}
    if (mounted) setState(() => _downloadingSurah = null);
  }

  Future<void> _downloadFullQuran() async {
    setState(() {
      _isBatchDownloading = true;
      _cancelBatch = false;
    });
    final appState = context.read<AppState>();
    for (int s = 1; s <= 114; s++) {
      if (_cancelBatch || !mounted) break;
      if (appState.downloadedSurahs.contains(s)) continue;
      setState(() => _downloadingSurah = s);
      try {
        await QuranApiService.fetchSurah(s);
        if (mounted) await appState.markSurahDownloaded(s);
      } catch (_) {}
    }
    if (mounted) {
      setState(() {
        _isBatchDownloading = false;
        _downloadingSurah = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final doneCount = appState.downloadedSurahs.length;
    final pct = (doneCount / 114).clamp(0.0, 1.0);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('آف لائن مکمل قرآن مجید', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                      Text('$doneCount / 114 سورتیں',
                          style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.emeraldDeep)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(value: pct, minHeight: 8, color: AppColors.emeraldLight),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: _isBatchDownloading ? Colors.redAccent : AppColors.emeraldDeep,
                      foregroundColor: _isBatchDownloading ? Colors.white : AppColors.gold,
                    ),
                    onPressed: _isBatchDownloading
                        ? () => setState(() => _cancelBatch = true)
                        : _downloadFullQuran,
                    icon: Icon(_isBatchDownloading ? Icons.stop_rounded : Icons.cloud_download_rounded),
                    label: Text(
                      _isBatchDownloading
                          ? 'ڈاؤنلوڈ روکیں (سورۃ ${_downloadingSurah ?? ""})'
                          : 'مکمل قرآن ڈاؤنلوڈ کریں (تمام 114 سورتیں)',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
            itemCount: kSurahs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemBuilder: (_, i) {
              final s = kSurahs[i];
              final isDone = appState.downloadedSurahs.contains(s.number);
              final isBusy = _downloadingSurah == s.number;
              return Card(
                child: ListTile(
                  title: Text('${s.number}. ${s.nameAr} (${s.englishName})',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                  subtitle: Text('${s.numberOfAyahs} آیات', style: const TextStyle(fontSize: 11)),
                  trailing: isBusy
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                      : isDone
                          ? const Icon(Icons.check_circle_rounded, color: AppColors.emeraldLight)
                          : IconButton(
                              icon: const Icon(Icons.download_rounded, color: AppColors.emeraldDeep),
                              onPressed: () => _downloadSurah(s.number),
                            ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// 9. Community Dua Wall + Fixed Top Dua for Usman + Ameen Counter!
class _DuaRequestView extends StatefulWidget {
  const _DuaRequestView();
  @override
  State<_DuaRequestView> createState() => _DuaRequestViewState();
}

class _DuaRequestViewState extends State<_DuaRequestView> {
  final _nameCtrl = TextEditingController();
  final _duaCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // FIXED TOP PINNED DUA FOR USMAN WITH AMEEN BUTTON & LIVE COUNTER
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF064E3B), Color(0xFF0A6E58), Color(0xFF042A20)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.gold, width: 1.8),
            boxShadow: [
              BoxShadow(
                color: AppColors.emeraldDeep.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Icon(Icons.push_pin_rounded, color: AppColors.gold, size: 17),
                  SizedBox(width: 6),
                  Text(
                    'خصوصی دعا — عثمان محبوب (Usman)',
                    style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800, fontSize: 13.5),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'یا اللہ! اس صدقہ جاریہ ایپ کے خالق عثمان (Usman)، ان کے والدین اور گھر والوں کو صحت، ایمان، رزقِ حلال میں برکت، دینی و دنیاوی کامیابی اور جنت الفردوس عطا فرما۔ آمین یا رب العالمین 🤲',
                style: AppTheme.urduStyle(fontSize: 13.5, color: Colors.white, height: 1.75),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'کل آمین کہنے والے: ${appState.usmanAmeenCount}',
                    style: const TextStyle(color: AppColors.goldSoft, fontWeight: FontWeight.w800, fontSize: 12.5),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: appState.hasSaidAmeenForUsman
                          ? AppColors.emeraldLight
                          : AppColors.gold,
                      foregroundColor: AppColors.emeraldDeep,
                    ),
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      appState.toggleUsmanAmeen();
                    },
                    icon: Icon(
                      appState.hasSaidAmeenForUsman ? Icons.check_rounded : Icons.volunteer_activism_rounded,
                      size: 17,
                    ),
                    label: Text(
                      appState.hasSaidAmeenForUsman ? 'آمین کہہ دیا ✓' : 'آمین کہیں 🤲',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Submit New Dua Form
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('اپنی دعا لکھیں — سب یوزرز آمین کہیں گے 🤲',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                const SizedBox(height: 10),
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'آپ کا نام (اختیاری)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _duaCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'اپنی دعا یہاں لکھیں...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.emeraldDeep,
                    foregroundColor: AppColors.gold,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    if (_duaCtrl.text.trim().isEmpty) return;
                    appState.addCommunityDua(_nameCtrl.text, _duaCtrl.text);
                    context.read<AudioPlayerService>().playShortTakbeerSound();
                    _nameCtrl.clear();
                    _duaCtrl.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('آپ کی دعا شامل ہو گئی! (7 دن تک محفوظ رہے گی) 🤲'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text('دعا بھیجیں اور سب کو نوٹیفکیشن دیں', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('حقیقی دعائیں (7 دن بعد خودکار صاف)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            if (appState.communityDuas.isNotEmpty)
              TextButton.icon(
                onPressed: () => appState.clearAllCommunityDuas(),
                icon: const Icon(Icons.delete_sweep_rounded, size: 16, color: Colors.redAccent),
                label: const Text('صاف کریں', style: TextStyle(fontSize: 11.5, color: Colors.redAccent)),
              ),
          ],
        ),
        const SizedBox(height: 8),

        if (appState.communityDuas.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'ابھی تک کوئی نئی دعا شامل نہیں کی گئی۔ اوپر اپنی دعا لکھ کر بھیجیں — 7 دن بعد پرانی دعائیں خودکار صاف ہو جاتی ہیں۔',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5),
              ),
            ),
          )
        else
        ...appState.communityDuas.map((d) {
          final said = d['saidAmeen'] == true;
          final count = (d['ameenCount'] as num?)?.toInt() ?? 1;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('🤲 ${d['name']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                      Text('${d['time'] ?? ''}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('${d['text']}', style: AppTheme.urduStyle(fontSize: 13.5, height: 1.7)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('کل آمین: $count', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppColors.emeraldDeep)),
                      FilledButton.tonalIcon(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          appState.sayAmeenForDua(d['id'].toString());
                        },
                        icon: Icon(said ? Icons.check_rounded : Icons.favorite_rounded,
                            size: 16, color: said ? AppColors.emeraldDeep : Colors.pinkAccent),
                        label: Text(said ? 'آمین کہہ دیا ($count)' : 'آمین کہیں 🤲'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

// 10. Scholarly Correction & Contact (Real Email + WhatsApp + Portfolio Website!)
class _CorrectionContactView extends StatefulWidget {
  const _CorrectionContactView();
  @override
  State<_CorrectionContactView> createState() => _CorrectionContactViewState();
}

class _CorrectionContactViewState extends State<_CorrectionContactView> {
  final _nameCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  bool _sending = false;

  static const _whatsapp = '+966503763410';
  static const _email = 'itsusmanmehboob@gmail.com';
  static const _website = 'https://usmanmehboobportfolio.web.app/';

  Future<void> _sendEmail() async {
    if (_msgCtrl.text.trim().isEmpty) return;
    setState(() => _sending = true);
    try {
      await http.post(
        Uri.parse('https://formsubmit.co/ajax/$_email'),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({
          'name': _nameCtrl.text.trim().isEmpty ? 'Noor-e-Quran User' : _nameCtrl.text.trim(),
          'message': _msgCtrl.text.trim(),
          '_subject': 'Noor-e-Quran App — اصلاح / پیغام',
        }),
      ).timeout(const Duration(seconds: 10));
    } catch (_) {}
    if (!mounted) return;
    setState(() => _sending = false);
    _nameCtrl.clear();
    _msgCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('جزاک اللہ خیراً! آپ کا پیغام itsusmanmehboob@gmail.com پر ارسال کر دیا گیا ہے۔'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ہماری اصلاح اور رابطہ (Usman Mehboob)',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 6),
                const Text(
                  'کسی بھی آیت، ترجمہ، حدیث یا ایپ کی بہتری کے لیے براہِ کرم رابطہ فرمائیں۔',
                  style: TextStyle(fontSize: 12.5),
                ),
                const Divider(height: 22),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF16A34A),
                    child: Icon(Icons.phone_rounded, color: Colors.white, size: 19),
                  ),
                  title: const Text('واٹس ایپ / رابطہ نمبر', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  subtitle: const Text(_whatsapp, textDirection: TextDirection.ltr),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    onPressed: () {
                      Clipboard.setData(const ClipboardData(text: _whatsapp));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('واٹس ایپ نمبر کاپی ہو گیا'), behavior: SnackBarBehavior.floating),
                      );
                    },
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE11D48),
                    child: Icon(Icons.email_rounded, color: Colors.white, size: 19),
                  ),
                  title: const Text('ای میل (Email)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  subtitle: const Text(_email, textDirection: TextDirection.ltr),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    onPressed: () {
                      Clipboard.setData(const ClipboardData(text: _email));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('ای میل کاپی ہو گیا'), behavior: SnackBarBehavior.floating),
                      );
                    },
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF2563EB),
                    child: Icon(Icons.language_rounded, color: Colors.white, size: 19),
                  ),
                  title: const Text('ویب سائٹ (Portfolio)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  subtitle: const Text(_website, textDirection: TextDirection.ltr, style: TextStyle(color: Color(0xFF2563EB))),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    onPressed: () {
                      Clipboard.setData(const ClipboardData(text: _website));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('ویب سائٹ لنک کاپی ہو گیا'), behavior: SnackBarBehavior.floating),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _nameCtrl,
          decoration: const InputDecoration(labelText: 'آپ کا نام', border: OutlineInputBorder(), isDense: true),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _msgCtrl,
          maxLines: 4,
          decoration: const InputDecoration(labelText: 'اپنا پیغام یا اصلاح یہاں لکھیں (براہ راست ای میل جائے گی)...', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.emeraldDeep,
            foregroundColor: AppColors.gold,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: _sending ? null : _sendEmail,
          icon: _sending
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.gold))
              : const Icon(Icons.send_rounded),
          label: Text(_sending ? 'بھیجا جا رہا ہے...' : 'ای میل ارسال کریں', style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}

// Qibla, Kalimas, Zakat Views
class _QiblaView extends StatelessWidget {
  const _QiblaView();
  static double _qiblaBearing(double lat, double lon) {
    const kaabaLat = 21.4225 * math.pi / 180.0;
    const kaabaLon = 39.8262 * math.pi / 180.0;
    final userLat = lat * math.pi / 180.0;
    final dLon = kaabaLon - (lon * math.pi / 180.0);
    final y = math.sin(dLon);
    final x = math.cos(userLat) * math.tan(kaabaLat) - math.sin(userLat) * math.cos(dLon);
    return (math.atan2(y, x) * 180.0 / math.pi + 360.0) % 360.0;
  }

  static double _distanceKm(double lat, double lon) {
    const r = 6371.0;
    final dLat = (21.4225 - lat) * math.pi / 180.0;
    final dLon = (39.8262 - lon) * math.pi / 180.0;
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat * math.pi / 180.0) * math.cos(21.4225 * math.pi / 180.0) * math.sin(dLon / 2) * math.sin(dLon / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>().settings;
    final bearing = _qiblaBearing(s.latitude, s.longitude);
    final km = _distanceKm(s.latitude, s.longitude).round();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(s.cityName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 6),
            Text('خانہ کعبہ کا فاصلہ: $km کلومیٹر', style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 28),
            Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(colors: [Color(0xFF0A6652), AppColors.emeraldDeep]),
                border: Border.all(color: AppColors.gold, width: 4),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Positioned(top: 14, child: Text('N', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w900))),
                  const Positioned(bottom: 14, child: Text('S', style: TextStyle(color: Colors.white54))),
                  const Positioned(right: 16, child: Text('E', style: TextStyle(color: Colors.white54))),
                  const Positioned(left: 16, child: Text('W', style: TextStyle(color: Colors.white54))),
                  Transform.rotate(
                    angle: bearing * math.pi / 180.0,
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [Icon(Icons.navigation_rounded, size: 78, color: AppColors.gold), SizedBox(height: 24)],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(color: AppColors.emeraldDeep, borderRadius: BorderRadius.circular(16)),
              child: Text('قبلہ زاویہ: ${bearing.toStringAsFixed(1)}°',
                  style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800, fontSize: 15)),
            ),
          ],
        ),
      ),
    );
  }
}

class _KalimasView extends StatelessWidget {
  const _KalimasView();
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: kSixKalimas.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final k = kSixKalimas[i];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('${k.number}. ${k.titleUr}', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: cs.primary)),
                const SizedBox(height: 10),
                Text(k.arabic, textAlign: TextAlign.right, style: AppTheme.arabicStyle(fontSize: 22, color: cs.onSurface)),
                const SizedBox(height: 8),
                Text(k.urdu, textAlign: TextAlign.right, style: AppTheme.urduStyle(fontSize: 13.5, color: cs.onSurfaceVariant)),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ZakatView extends StatefulWidget {
  const _ZakatView();
  @override
  State<_ZakatView> createState() => _ZakatViewState();
}

class _ZakatViewState extends State<_ZakatView> {
  final _cashCtrl = TextEditingController();
  final _goldCtrl = TextEditingController();
  final _debtCtrl = TextEditingController();
  double _net = 0;
  void _calc() {
    final cash = double.tryParse(_cashCtrl.text) ?? 0;
    final gold = double.tryParse(_goldCtrl.text) ?? 0;
    final debt = double.tryParse(_debtCtrl.text) ?? 0;
    setState(() => _net = (cash + gold - debt).clamp(0, double.infinity));
  }

  @override
  Widget build(BuildContext context) {
    final zakat = _net * 0.025;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(controller: _cashCtrl, keyboardType: TextInputType.number, onChanged: (_) => _calc(), decoration: const InputDecoration(labelText: 'نقد رقم اور بینک بیلنس (PKR)', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: _goldCtrl, keyboardType: TextInputType.number, onChanged: (_) => _calc(), decoration: const InputDecoration(labelText: 'سونا / چاندی / کاروباری مال (PKR)', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: _debtCtrl, keyboardType: TextInputType.number, onChanged: (_) => _calc(), decoration: const InputDecoration(labelText: 'واجب الادا قرض', border: OutlineInputBorder())),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.emeraldDeep, Color(0xFF0F766E)]),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              const Text('واجب الادا زکوٰۃ (2.5%)', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('Rs. ${zakat.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      ],
    );
  }
}
