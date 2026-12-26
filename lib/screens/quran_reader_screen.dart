import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import '../data/quran_metadata.dart';
import '../models/quran_models.dart';
import '../services/app_state.dart';
import '../services/audio_player_service.dart';
import '../services/bookmark_resolver.dart';
import '../services/quran_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/luxury_ui.dart';
import '../widgets/tajweed_text.dart';

class QuranReaderScreen extends StatefulWidget {
  final QuranNavigationTarget? target;

  const QuranReaderScreen({super.key, this.target});

  @override
  State<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends State<QuranReaderScreen> {
  final ItemScrollController _itemScrollController = ItemScrollController();
  final ScrollOffsetController _scrollOffsetController = ScrollOffsetController();
  final ItemPositionsListener _itemPositionsListener = ItemPositionsListener.create();

  List<Ayah> _ayahs = [];
  bool _isLoading = true;
  String? _error;
  int _loadedSurah = 0;
  int _lastNonce = -1;
  int _initialScrollIndex = 0;
  int _visibleJuz = 1;
  int? _highlightedAyahNumber;
  Timer? _highlightTimer;

  // Smooth Auto-Scroll State
  bool _isAutoScrolling = false;
  double _autoScrollSpeed = 1.0;
  Timer? _autoScrollTimer;
  Timer? _readingTimeTimer;

  @override
  void initState() {
    super.initState();
    _itemPositionsListener.itemPositions.addListener(_onVisibleItemsChanged);
    // Track live Quran reading minutes for the Home Speedometer Engagement Meter
    _readingTimeTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) {
        context.read<AppState>().addQuranReadingMinutes(1);
      }
    });
  }

  @override
  void didUpdateWidget(covariant QuranReaderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.target != null && widget.target != oldWidget.target) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _applyNavigationTarget(widget.target!);
      });
    }
  }

  void _onVisibleItemsChanged() {
    if (!mounted || _ayahs.isEmpty) return;
    final positions = _itemPositionsListener.itemPositions.value;
    if (positions.isEmpty) return;
    final firstVisible = positions
        .where((p) => p.itemTrailingEdge > 0)
        .fold<ItemPosition?>(null, (best, cur) {
      if (best == null || cur.index < best.index) return cur;
      return best;
    });
    if (firstVisible == null) return;
    final ayahIdx = (firstVisible.index - 1).clamp(0, _ayahs.length - 1);
    final juz = _ayahs[ayahIdx].juz;
    if (juz != _visibleJuz) {
      setState(() => _visibleJuz = juz);
    }
  }

  @override
  void dispose() {
    _itemPositionsListener.itemPositions.removeListener(_onVisibleItemsChanged);
    _highlightTimer?.cancel();
    _readingTimeTimer?.cancel();
    _autoScrollTimer?.cancel();
    super.dispose();
  }

  void _triggerHighlight(int ayahNumber) {
    _highlightTimer?.cancel();
    if (!mounted) return;
    setState(() => _highlightedAyahNumber = ayahNumber);
    _highlightTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _highlightedAyahNumber = null);
      }
    });
  }

  void _jumpToIndexWhenReady(
    int targetIndex, {
    int retriesLeft = 10,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_itemScrollController.isAttached) {
        _itemScrollController.jumpTo(
          index: targetIndex,
          alignment: targetIndex == 0 ? 0.0 : 0.08,
        );
      } else if (retriesLeft > 0) {
        Future.delayed(const Duration(milliseconds: 35), () {
          if (mounted) {
            _jumpToIndexWhenReady(targetIndex, retriesLeft: retriesLeft - 1);
          }
        });
      }
    });
  }

  Future<void> _applyNavigationTarget(QuranNavigationTarget rawTarget) async {
    final target = BookmarkResolver.resolveTarget(
      surahNumber: rawTarget.surahNumber,
      ayahNumber: rawTarget.ayahNumber,
      juzNumber: rawTarget.juzNumber,
      mushafPage: rawTarget.mushafPage,
      mode: rawTarget.mode,
      bookmarkId: rawTarget.bookmarkId,
      highlightTarget: rawTarget.highlightTarget,
      wasRepaired: rawTarget.wasRepaired,
      nonce: rawTarget.nonce,
    );

    if (target.wasRepaired && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'پرانی نشانی درست کر دی گئی: پارہ ${target.juzNumber} • آیت ${target.ayahNumber}',
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }

    // If the same Surah is already loaded, jump immediately without reloading!
    if (_loadedSurah == target.surahNumber && !_isLoading && _ayahs.isNotEmpty) {
      final targetIndex = BookmarkResolver.resolveReaderListIndex(_ayahs, target);
      setState(() => _visibleJuz = target.juzNumber);
      _jumpToIndexWhenReady(targetIndex);
      if (target.highlightTarget || target.ayahNumber > 1) {
        _triggerHighlight(target.ayahNumber);
      }
      final meta = getSurahMeta(target.surahNumber);
      context.read<AppState>().saveLastRead(LastReadPosition(
            surahNumber: target.surahNumber,
            ayahNumber: target.ayahNumber,
            surahName: meta.nameAr,
            juzNumber: target.juzNumber,
          ));
      return;
    }

    await _loadSurah(target);
  }

  Future<void> _loadSurah(QuranNavigationTarget target) async {
    setState(() {
      _isLoading = true;
      _error = null;
      _loadedSurah = target.surahNumber;
      _visibleJuz = target.juzNumber;
    });
    try {
      final list = await QuranApiService.fetchSurah(target.surahNumber);
      if (!mounted) return;
      final targetIndex = BookmarkResolver.resolveReaderListIndex(list, target);
      final targetAyahObj = list.firstWhere(
        (a) => a.numberInSurah == target.ayahNumber,
        orElse: () => list.isNotEmpty
            ? list.first
            : Ayah(
                number: 1,
                numberInSurah: target.ayahNumber,
                juz: target.juzNumber,
                textArabic: '',
                translationUr: '',
                translationEn: '',
              ),
      );

      setState(() {
        _ayahs = list;
        _initialScrollIndex = targetIndex;
        _visibleJuz = targetAyahObj.juz;
        _isLoading = false;
      });

      final meta = getSurahMeta(target.surahNumber);
      if (mounted) {
        context.read<AppState>().saveLastRead(LastReadPosition(
              surahNumber: target.surahNumber,
              ayahNumber: target.ayahNumber,
              surahName: meta.nameAr,
              juzNumber: targetAyahObj.juz,
            ));
      }

      if (targetIndex > 0) {
        _jumpToIndexWhenReady(targetIndex);
      }
      if (target.highlightTarget || target.ayahNumber > 1) {
        _triggerHighlight(target.ayahNumber);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'سورت لوڈ نہیں ہو سکی۔ براہ کرم انٹرنیٹ چیک کریں۔';
      });
    }
  }

  void _toggleAutoScroll() {
    setState(() {
      _isAutoScrolling = !_isAutoScrolling;
    });
    _autoScrollTimer?.cancel();
    if (_isAutoScrolling) {
      _autoScrollTimer = Timer.periodic(const Duration(milliseconds: 60), (_) {
        if (!mounted || !_itemScrollController.isAttached) return;
        _scrollOffsetController.animateScroll(
          offset: 2.2 * _autoScrollSpeed,
          duration: const Duration(milliseconds: 55),
          curve: Curves.linear,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final audio = context.watch<AudioPlayerService>();
    final settings = appState.settings;
    final cs = Theme.of(context).colorScheme;
    final activeTarget = widget.target ?? appState.activeReaderTarget;

    if (_loadedSurah != activeTarget.surahNumber ||
        _lastNonce != activeTarget.nonce) {
      _lastNonce = activeTarget.nonce;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _applyNavigationTarget(activeTarget);
      });
    }

    final meta = getSurahMeta(activeTarget.surahNumber);

    return Stack(
      children: [
        Column(
          children: [
            // Sleek Compact Surah Navigation Header Bar with Back + Continue-in-Background Audio Toggle
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: cs.surface,
                border: Border(bottom: BorderSide(color: cs.outline)),
              ),
              child: Row(
                children: [
                  // Back Button: Stops audio unless 'Continue in Background' is ON
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.arrow_back_rounded, size: 20),
                    tooltip: audio.continueInBackground
                        ? 'واپس (آڈیو بیک گراؤنڈ میں جاری رہے گی)'
                        : 'واپس (آڈیو بند ہو جائے گی)',
                    onPressed: () {
                      if (!audio.continueInBackground && audio.isVisible) {
                        audio.closePlayer();
                      }
                      appState.setTab(2); // Back to Siparas/Surahs Index
                    },
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.chevron_left_rounded),
                    tooltip: 'پچھلی سورت',
                    onPressed: meta.number > 1
                        ? () => appState.openSurahAyah(meta.number - 1)
                        : null,
                  ),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => appState.setTab(2),
                      child: Column(
                        children: [
                          Text(
                            'سورۃ ${meta.nameAr} (${meta.englishName})',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${meta.isMeccan ? 'مکی' : 'مدنی'} • ${meta.numberOfAyahs} آیات • پارہ $_visibleJuz',
                            style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.chevron_right_rounded),
                    tooltip: 'اگلی سورت',
                    onPressed: meta.number < 114
                        ? () => appState.openSurahAyah(meta.number + 1)
                        : null,
                  ),
                  // 1-Click Hide / Show Translation Toggle Pill right in Quran Reader Top Bar!
                  Tooltip(
                    message: settings.translationMode == 'none'
                        ? 'ترجمہ دکھائیں (Show Translation)'
                        : 'ترجمہ چھپائیں (Hide Translation)',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        final isHidden = settings.translationMode == 'none';
                        appState.updateSettings(
                          settings.copyWith(translationMode: isHidden ? 'ur' : 'none'),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(isHidden ? 'تمام آیات کا ترجمہ آن کر دیا گیا' : 'ترجمہ ہائیڈ کر دیا گیا (صرف عربی)'),
                            duration: const Duration(seconds: 1),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                        decoration: BoxDecoration(
                          color: settings.translationMode != 'none'
                              ? AppColors.emeraldDeep
                              : cs.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: settings.translationMode != 'none'
                                ? AppColors.limeShine
                                : cs.outline,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.translate_rounded,
                              size: 14,
                              color: settings.translationMode != 'none'
                                  ? Colors.white
                                  : cs.onSurfaceVariant,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'ترجمہ',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: settings.translationMode != 'none'
                                    ? Colors.white
                                    : cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  // Small "Continue in Background" sign
                  Tooltip(
                    message: audio.continueInBackground
                        ? 'بیک گراؤنڈ آڈیو آن ہے (ایپ بند ہونے پر بھی چلے گی)'
                        : 'بیک گراؤنڈ آڈیو آف ہے (واپس جانے پر بند ہو گی)',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        audio.toggleContinueInBackground();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(audio.continueInBackground
                                ? 'بیک گراؤنڈ تلاوت آن کر دی گئی 🎧'
                                : 'واپس جانے پر آڈیو خودکار بند ہو گی'),
                            duration: const Duration(seconds: 2),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: audio.continueInBackground
                              ? AppColors.emeraldDeep
                              : cs.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: audio.continueInBackground
                                ? AppColors.gold
                                : cs.outline,
                          ),
                        ),
                        child: Icon(
                          Icons.headphones_rounded,
                          size: 17,
                          color: audio.continueInBackground
                              ? AppColors.gold
                              : cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Reader Body (Authentic Luxury Mushaf Paper View)
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFF0B1411)
                      : const Color(0xFFF6EEDB),
                ),
                child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.wifi_off_rounded, size: 42),
                                const SizedBox(height: 10),
                                Text(_error!, textAlign: TextAlign.center),
                                const SizedBox(height: 12),
                                FilledButton(
                                  onPressed: () => _loadSurah(activeTarget),
                                  child: const Text('دوبارہ کوشش کریں'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ScrollablePositionedList.builder(
                          key: ValueKey<String>('surah_${_loadedSurah}_$_initialScrollIndex'),
                          itemScrollController: _itemScrollController,
                          scrollOffsetController: _scrollOffsetController,
                          itemPositionsListener: _itemPositionsListener,
                          initialScrollIndex: _initialScrollIndex.clamp(
                            0,
                            _ayahs.length,
                          ),
                          initialAlignment: _initialScrollIndex == 0 ? 0.0 : 0.08,
                          padding: EdgeInsets.fromLTRB(
                            14,
                            12,
                            14,
                            MediaQuery.paddingOf(context).bottom + 130,
                          ),
                          physics: const BouncingScrollPhysics(),
                          itemCount: _ayahs.length + 1,
                          itemBuilder: (ctx, index) {
                            final accent = Color(settings.accentColorValue);
                            final accentDark = AppTheme.darken(accent, 0.16);
                            final isDark = Theme.of(context).brightness == Brightness.dark;

                            if (index == 0) {
                              // Floral Ornamental Mushaf Surah Header Banner
                              return Container(
                                margin: const EdgeInsets.only(bottom: 14),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topRight,
                                    end: Alignment.bottomLeft,
                                    colors: isDark
                                        ? [AppColors.darkCard, AppTheme.darken(accent, 0.24)]
                                        : [accent, accentDark],
                                  ),
                                  borderRadius: BorderRadius.circular(22),
                                  boxShadow: [
                                    BoxShadow(
                                      color: accent.withValues(alpha: 0.28),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: CustomPaint(
                                  painter: FloralOrnamentPainter(
                                    accentColor: Colors.white,
                                    goldColor: AppColors.goldLight,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 30,
                                      vertical: 22,
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          '❀  ${meta.nameAr}  ❀',
                                          textAlign: TextAlign.center,
                                          style: AppTheme.arabicStyle(
                                            fontSize: 28,
                                            color: AppColors.goldLight,
                                            fontWeight: FontWeight.w700,
                                            height: 1.35,
                                          ),
                                        ),
                                        if (meta.number != 1 && meta.number != 9) ...[
                                          const SizedBox(height: 8),
                                          Text(
                                            'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                                            textAlign: TextAlign.center,
                                            style: AppTheme.arabicStyle(
                                              fontSize: 22,
                                              color: Colors.white,
                                              height: 1.5,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }

                            final ayah = _ayahs[index - 1];
                            final nextAyah = index < _ayahs.length ? _ayahs[index] : null;
                            final currentJuzMeta = kJuzList.firstWhere(
                              (j) => j.juzNumber == ayah.juz,
                              orElse: () => kJuzList.first,
                            );
                            final bool isEndOfSipara = ayah.juz < 30 &&
                                ((nextAyah != null && nextAyah.juz > ayah.juz) ||
                                    (currentJuzMeta.endSurahNumber == meta.number &&
                                        currentJuzMeta.endAyahNumber == ayah.numberInSurah));
                            final JuzMeta? nextJuzMeta = isEndOfSipara
                                ? kJuzList.firstWhere((j) => j.juzNumber == ayah.juz + 1)
                                : null;

                            final isPlayingThis = audio.isVisible &&
                                !audio.isAdhanPreview &&
                                audio.surahNumber == meta.number &&
                                audio.ayahNumber == ayah.numberInSurah &&
                                audio.isPlaying;
                            final isFav = appState.isFavoriteAyah(
                              meta.number,
                              ayah.numberInSurah,
                            );

                            final hideActions =
                                appState.isFocusMode && appState.focusHideAyahActions;
                            final isHighlighted =
                                _highlightedAyahNumber == ayah.numberInSurah;

                            // Mushaf Paper Ayah Card (single-tap toggles Focus Mode if enabled)
                            final ayahCard = GestureDetector(
                              behavior: HitTestBehavior.translucent,
                              onTap: appState.focusTapToToggle
                                  ? () => appState.toggleFocusMode()
                                  : null,
                              child: AnimatedContainer(
                              duration: const Duration(milliseconds: 420),
                              curve: Curves.easeOutCubic,
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: isHighlighted
                                    ? (isDark
                                        ? const Color(0xFF103B30)
                                        : const Color(0xFFE6F7F1))
                                    : (isDark ? AppColors.darkCard : AppColors.mushafPaper),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isHighlighted
                                      ? AppColors.gold
                                      : isPlayingThis
                                          ? AppColors.gold
                                          : (isDark
                                              ? accent.withValues(alpha: 0.35)
                                              : AppColors.mushafBorder),
                                  width: isHighlighted ? 2.4 : (isPlayingThis ? 2.0 : 1.15),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: isHighlighted
                                        ? const Color(0xFF10B981).withValues(alpha: 0.32)
                                        : Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
                                    blurRadius: isHighlighted ? 18 : 10,
                                    spreadRadius: isHighlighted ? 1.5 : 0,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    // Top Action Row
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 11,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: accent.withValues(alpha: isDark ? 0.28 : 0.12),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: AppColors.gold.withValues(alpha: 0.55),
                                            ),
                                          ),
                                          child: Text(
                                            '﴿${ayah.numberInSurah}﴾ • پارہ ${ayah.juz}',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w900,
                                              color: isDark ? AppColors.goldLight : accent,
                                            ),
                                          ),
                                        ),
                                        if (ayah.sajda) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.redAccent.withValues(alpha: 0.14),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: const Text(
                                              'سجدہ',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: Colors.redAccent,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ],
                                        const Spacer(),
                                        // Shining Vibrant Action Buttons (smoothly hidden in Khushoo / Focus Mode)
                                        AnimatedSlide(
                                          duration: const Duration(milliseconds: 220),
                                          curve: Curves.easeInOutCubic,
                                          offset: hideActions
                                              ? const Offset(0, -0.45)
                                              : Offset.zero,
                                          child: AnimatedOpacity(
                                            duration: const Duration(milliseconds: 200),
                                            opacity: hideActions ? 0.0 : 1.0,
                                            child: IgnorePointer(
                                              ignoring: hideActions,
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  _ShiningActionIcon(
                                                    icon: isPlayingThis
                                                        ? Icons.pause_rounded
                                                        : Icons.play_arrow_rounded,
                                                    color: isPlayingThis
                                                        ? const Color(0xFFD97706)
                                                        : const Color(0xFF059669),
                                                    filled: isPlayingThis,
                                                    tooltip: 'تلاوت سنیں',
                                                    onTap: () {
                                                      if (isPlayingThis) {
                                                        audio.togglePlay();
                                                      } else {
                                                        audio.playAyah(
                                                          meta.number,
                                                          ayah.numberInSurah,
                                                          reciterId: settings.reciterId,
                                                        );
                                                      }
                                                    },
                                                  ),
                                                  const SizedBox(width: 6),
                                                  _ShiningActionIcon(
                                                    icon: Icons.bookmark_add_rounded,
                                                    color: const Color(0xFFD97706),
                                                    tooltip: 'پارہ ${ayah.juz} کی نشانی لگائیں',
                                                    onTap: () {
                                                      appState.saveSiparaMarker(
                                                        juzNumber: ayah.juz,
                                                        surahNumber: meta.number,
                                                        surahName: meta.nameAr,
                                                        ayahNumber: ayah.numberInSurah,
                                                        label: 'روزانہ تلاوت',
                                                        color: 'gold',
                                                      );
                                                      ScaffoldMessenger.of(context).showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                            'پارہ ${ayah.juz} کی نشانی محفوظ ہو گئی (آیت ${ayah.numberInSurah})',
                                                          ),
                                                          behavior: SnackBarBehavior.floating,
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                  const SizedBox(width: 6),
                                                  _ShiningActionIcon(
                                                    icon: isFav
                                                        ? Icons.favorite_rounded
                                                        : Icons.favorite_border_rounded,
                                                    color: const Color(0xFFE11D48),
                                                    filled: isFav,
                                                    tooltip: 'پسندیدہ',
                                                    onTap: () {
                                                      appState.toggleFavoriteAyah(FavoriteAyah(
                                                        surahNumber: meta.number,
                                                        ayahNumber: ayah.numberInSurah,
                                                        surahName: meta.nameAr,
                                                        snippet: ayah.translationUr.isNotEmpty
                                                            ? ayah.translationUr
                                                            : ayah.textArabic,
                                                      ));
                                                    },
                                                  ),
                                                  const SizedBox(width: 6),
                                                  _ShiningActionIcon(
                                                    icon: Icons.copy_rounded,
                                                    color: const Color(0xFF0284C7),
                                                    tooltip: 'کاپی کریں',
                                                    onTap: () {
                                                      Clipboard.setData(ClipboardData(
                                                        text:
                                                            '${ayah.textArabic}\n${ayah.translationUr}\n— سورۃ ${meta.nameAr} (${meta.number}:${ayah.numberInSurah})',
                                                      ));
                                                      ScaffoldMessenger.of(context).showSnackBar(
                                                        const SnackBar(
                                                          content: Text('آیت کاپی ہو گئی'),
                                                          behavior: SnackBarBehavior.floating,
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    // Arabic Verse with Real Tajweed Colors & Crisp Mushaf Ink
                                    TajweedText(
                                      text: ayah.textArabic,
                                      fontSize: settings.arabicFontSize,
                                      baseColor: isDark ? Colors.white : AppColors.mushafInk,
                                      enabled: settings.tajweedColors,
                                      fontFamily: settings.arabicFontFamily,
                                    ),
                                    // Crisp High-Contrast Translation
                                    if (settings.translationMode != 'none') ...[
                                      const SizedBox(height: 10),
                                      Divider(
                                        color: isDark
                                            ? cs.outline
                                            : AppColors.mushafBorder.withValues(alpha: 0.7),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        settings.translationMode == 'en'
                                            ? ayah.translationEn
                                            : ayah.translationUr,
                                        textAlign: settings.translationMode == 'en'
                                            ? TextAlign.left
                                            : TextAlign.right,
                                        textDirection: settings.translationMode == 'en'
                                            ? TextDirection.ltr
                                            : TextDirection.rtl,
                                        style: settings.translationMode == 'en'
                                            ? TextStyle(
                                                fontSize: settings.translationFontSize,
                                                color: cs.onSurface,
                                                fontWeight: FontWeight.w500,
                                                height: 1.55,
                                              )
                                            : AppTheme.urduStyle(
                                                fontSize: settings.translationFontSize,
                                                color: cs.onSurface,
                                                fontWeight: FontWeight.w600,
                                              ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              ),
                            );

                            if (!isEndOfSipara || nextJuzMeta == null) {
                              return ayahCard;
                            }

                            return Column(
                              children: [
                                ayahCard,
                                // GORGEOUS FLORAL-FRAMED NEXT-SIPARA COMPLETION CARD (پھولوں کے درمیان خوبصورت اگلے سپارے کا ٹائٹل)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 18, top: 6),
                                  decoration: BoxDecoration(
                                    color: isDark ? AppColors.darkCard : AppColors.mushafPaper,
                                    borderRadius: BorderRadius.circular(24),
                                    boxShadow: [
                                      BoxShadow(
                                        color: accent.withValues(alpha: 0.22),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: CustomPaint(
                                    painter: FloralOrnamentPainter(
                                      accentColor: accent,
                                      goldColor: AppColors.gold,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(28, 24, 28, 22),
                                      child: Column(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [accent, accentDark],
                                              ),
                                              borderRadius: BorderRadius.circular(20),
                                              border: Border.all(color: AppColors.gold),
                                            ),
                                            child: Text(
                                              '✨ الحمد للہ! پارہ ${ayah.juz} مکمل ہوا ✨',
                                              style: const TextStyle(
                                                color: AppColors.goldLight,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            '❀  پارہ ${nextJuzMeta.juzNumber} — ${nextJuzMeta.arabicName}  ❀',
                                            textAlign: TextAlign.center,
                                            style: AppTheme.arabicStyle(
                                              fontSize: 25,
                                              color: isDark ? AppColors.goldLight : accentDark,
                                              fontWeight: FontWeight.w700,
                                              height: 1.4,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            'آغاز: سورۃ ${nextJuzMeta.startSurahName} (آیت ${nextJuzMeta.startAyahNumber}) تا سورۃ ${nextJuzMeta.endSurahName}',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: cs.onSurface,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 14),
                                          AnimatedTapScale(
                                            onTap: () => appState.openSurahAyah(
                                              nextJuzMeta.startSurahNumber,
                                              ayahNumber: nextJuzMeta.startAyahNumber,
                                            ),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 24,
                                                vertical: 11,
                                              ),
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: [accent, accentDark],
                                                ),
                                                borderRadius: BorderRadius.circular(16),
                                                border: Border.all(
                                                  color: AppColors.gold,
                                                  width: 1.4,
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: accent.withValues(alpha: 0.35),
                                                    blurRadius: 10,
                                                    offset: const Offset(0, 4),
                                                  ),
                                                ],
                                              ),
                                              child: Text(
                                                'اگلا پارہ ${nextJuzMeta.juzNumber} شروع کریں',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 13.5,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
              ),
            ),
          ],
        ),

        // SafeArea-padded Auto-Scroll Floating Control (NEVER hidden behind Android system buttons!)
        Positioned(
          left: 14,
          bottom: MediaQuery.paddingOf(context).bottom + 20,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton.small(
                heroTag: 'autoScrollFab',
                backgroundColor: _isAutoScrolling ? AppColors.gold : AppColors.emeraldDeep,
                foregroundColor: _isAutoScrolling ? AppColors.emeraldDeep : AppColors.gold,
                onPressed: _toggleAutoScroll,
                tooltip: _isAutoScrolling ? 'اسکرول روکیں' : 'خودکار اسکرول',
                child: Icon(_isAutoScrolling ? Icons.pause_rounded : Icons.south_rounded),
              ),
              if (_isAutoScrolling) ...[
                const SizedBox(width: 6),
                Material(
                  color: AppColors.emeraldDeep.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      setState(() {
                        _autoScrollSpeed = _autoScrollSpeed >= 2.5
                            ? 0.5
                            : double.parse((_autoScrollSpeed + 0.5).toStringAsFixed(1));
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      child: Text(
                        '${_autoScrollSpeed.toStringAsFixed(1)}x',
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ShiningActionIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final bool filled;
  final String tooltip;
  final VoidCallback onTap;

  const _ShiningActionIcon({
    required this.icon,
    required this.color,
    this.filled = false,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: filled ? color : color.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: color.withValues(alpha: filled ? 1.0 : 0.35),
            ),
            boxShadow: filled
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.35),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Icon(
            icon,
            size: 17,
            color: filled ? Colors.white : color,
          ),
        ),
      ),
    );
  }
}
