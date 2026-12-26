import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'screens/more_hub_screen.dart';
import 'screens/prayer_screen.dart';
import 'screens/quran_index_screen.dart';
import 'screens/quran_reader_screen.dart';
import 'screens/settings_screen.dart';
import 'services/app_state.dart';
import 'services/audio_player_service.dart';
import 'theme/app_theme.dart';
import 'widgets/khushoo_focus_button.dart';
import 'widgets/mini_audio_player.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.init();
  final audioService = AudioPlayerService();
  audioService.reciterId = appState.settings.reciterId;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appState),
        ChangeNotifierProvider.value(value: audioService),
      ],
      child: const NoorEQuranApp(),
    ),
  );
}

class NoorEQuranApp extends StatelessWidget {
  const NoorEQuranApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppState>().settings;
    return MaterialApp(
      title: 'نورِ قرآن — Noor-e-Quran',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(
        settings.themeMode,
        accentColorValue: settings.accentColorValue,
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: settings.isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with SingleTickerProviderStateMixin {
  DateTime? _lastBackPress;
  int _lastSyncedTab = -1;
  bool _showSplash = true;
  bool _isNavBarVisible = true;
  late AnimationController _splashCtrl;
  late Animation<double> _splashOpacity;
  late Animation<double> _splashScale;

  @override
  void initState() {
    super.initState();
    _splashCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _splashOpacity = CurvedAnimation(
      parent: _splashCtrl,
      curve: const Interval(0.0, 0.72, curve: Curves.easeInOutCubic),
    );
    _splashScale = Tween<double>(begin: 0.88, end: 1.03).animate(
      CurvedAnimation(parent: _splashCtrl, curve: Curves.easeOutCubic),
    );
    _splashCtrl.forward().whenComplete(() {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) setState(() => _showSplash = false);
      });
    });
  }

  @override
  void dispose() {
    _splashCtrl.dispose();
    super.dispose();
  }

  static const _screens = <Widget>[
    HomeScreen(),
    QuranReaderScreen(),
    QuranIndexScreen(),
    PrayerScreen(),
    MoreHubScreen(),
  ];

  static const _titles = <String>[
    'نورِ قرآن',
    'قرآن مجید',
    'پارے، سورتیں اور نشانیاں',
    'اوقاتِ نماز و ہسٹری',
    'اسلامی خزانہ (مزید)',
  ];

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final settings = appState.settings;
    final accent = Color(settings.accentColorValue);
    final tabIdx = appState.selectedTabIndex.clamp(0, _screens.length - 1);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    // Keep mobile screen light ON automatically while reading Quran!
    if (_lastSyncedTab != tabIdx) {
      _lastSyncedTab = tabIdx;
      AudioPlayerService.setKeepScreenOn(
        tabIdx == 1 && settings.keepScreenAwake,
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (tabIdx != 0) {
          appState.setTab(0);
          return;
        }
        final now = DateTime.now();
        if (_lastBackPress == null ||
            now.difference(_lastBackPress!) > const Duration(milliseconds: 2500)) {
          _lastBackPress = now;
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'ایپ بند کرنے کے لیے دوبارہ بیک بٹن دبائیں',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              duration: const Duration(milliseconds: 2200),
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.fromLTRB(16, 0, 16, bottomInset + 72),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          );
        } else {
          // Second back press within 2.5s -> exit app cleanly!
          SystemNavigator.pop(animated: true);
        }
      },
      child: Stack(
        children: [
          Scaffold(
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(appState.isFocusMode ? 0 : 62),
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeInOutCubic,
                offset: appState.isFocusMode ? const Offset(0, -1) : Offset.zero,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 220),
                  opacity: appState.isFocusMode ? 0.0 : 1.0,
                  child: IgnorePointer(
                    ignoring: appState.isFocusMode,
                    child: AppBar(
              toolbarHeight: 62,
              flexibleSpace: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: Theme.of(context).brightness == Brightness.dark
                        ? [AppColors.darkCard, AppTheme.darken(accent, 0.25)]
                        : [accent, AppTheme.darken(accent, 0.12)],
                  ),
                ),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      gradient: const LinearGradient(
                        colors: [AppColors.gold, Color(0xFFFFF3C4), AppColors.gold],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.gold.withValues(alpha: 0.45),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: Image.asset(
                        'assets/logo.jpg',
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 40,
                          height: 40,
                          color: accent,
                          child: const Icon(Icons.menu_book_rounded, color: AppColors.gold, size: 22),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      _titles[tabIdx],
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        letterSpacing: 0.2,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              actions: [
                if (tabIdx != 2)
                  IconButton(
                    icon: const Icon(Icons.search_rounded, color: AppColors.goldLight),
                    tooltip: 'پارہ یا سورت تلاش کریں',
                    onPressed: () => appState.setTab(2),
                  ),
                IconButton(
                  icon: const Icon(Icons.settings_rounded, color: Colors.white),
                  tooltip: 'ترتیبات (Settings)',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => Scaffold(
                          appBar: AppBar(
                            title: const Text('ترتیبات (Settings)',
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          ),
                          body: const SettingsScreen(),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
                  ),
                ),
              ),
            ),
            body: Stack(
              children: [
                // Smooth fade + subtle lift transition on tab switch while keeping scroll state!
                TweenAnimationBuilder<double>(
                  key: ValueKey<int>(tabIdx),
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  builder: (context, val, child) {
                    return Opacity(
                      opacity: 0.45 + (val * 0.55),
                      child: Transform.translate(
                        offset: Offset(0, (1 - val) * 8),
                        child: child,
                      ),
                    );
                  },
                  child: IndexedStack(
                    index: tabIdx,
                    children: _screens,
                  ),
                ),

                // Properly SafeArea-padded floating "مینو" pill ABOVE Android system navigation buttons!
                if (!_isNavBarVisible && !appState.isFocusMode)
                  Positioned(
                    bottom: bottomInset + 14,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: () => setState(() => _isNavBarVisible = true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [accent, AppTheme.darken(accent, 0.14)],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.gold, width: 1.4),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.28),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.keyboard_arrow_up_rounded,
                                    color: AppColors.goldLight, size: 19),
                                SizedBox(width: 5),
                                Text(
                                  'مینو کھولیں',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            bottomNavigationBar: AnimatedSlide(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeInOutCubic,
              offset: (!_isNavBarVisible || appState.isFocusMode)
                  ? const Offset(0, 1)
                  : Offset.zero,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 220),
                opacity: (!_isNavBarVisible || appState.isFocusMode) ? 0.0 : 1.0,
                child: (!_isNavBarVisible || appState.isFocusMode)
                    ? const SizedBox.shrink()
                    : _LuxuryBottomNavBar(
                        accentColor: accent,
                        selectedIndex: tabIdx,
                        onSelect: (i) => appState.setTab(i),
                        onHide: () => setState(() => _isNavBarVisible = false),
                      ),
              ),
            ),
          ),

          // Global Draggable Mini Audio Player
          const DraggableMiniAudioPlayer(),

          // Global Movable Glassmorphism "Khushoo / Focus Mode" Floating Button
          if (!_showSplash) const KhushooFocusButton(),

          // Slow-Motion Luxury Splash Screen with Crisp White Bismillah
          if (_showSplash)
            Positioned.fill(
              child: AnimatedOpacity(
                opacity: _showSplash ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 450),
                child: Material(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppTheme.darken(accent, 0.18),
                          accent,
                          AppTheme.lighten(accent, 0.08),
                        ],
                      ),
                    ),
                    child: Center(
                      child: FadeTransition(
                        opacity: _splashOpacity,
                        child: ScaleTransition(
                          scale: _splashScale,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 28),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      colors: [AppColors.gold, Color(0xFFFFF3C4), AppColors.gold],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.gold.withValues(alpha: 0.45),
                                        blurRadius: 28,
                                      ),
                                    ],
                                  ),
                                  child: ClipOval(
                                    child: Image.asset(
                                      'assets/logo.jpg',
                                      width: 86,
                                      height: 86,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => CircleAvatar(
                                        radius: 42,
                                        backgroundColor: Colors.white,
                                        child: Icon(Icons.menu_book_rounded, color: accent, size: 42),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 26),
                                Text(
                                  'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                                  textAlign: TextAlign.center,
                                  textDirection: TextDirection.rtl,
                                  style: AppTheme.arabicStyle(
                                    fontSize: 32,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'نورِ قرآن',
                                  style: AppTheme.urduStyle(
                                    fontSize: 22,
                                    color: AppColors.goldLight,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LuxuryBottomNavBar extends StatelessWidget {
  final Color accentColor;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onHide;

  const _LuxuryBottomNavBar({
    required this.accentColor,
    required this.selectedIndex,
    required this.onSelect,
    required this.onHide,
  });

  static const _tabs = <({String asset, String label})>[
    (asset: 'assets/icons/icon_home.png', label: 'ہوم'),
    (asset: 'assets/icons/icon_quran.jpg', label: 'قرآن'),
    (asset: 'assets/icons/icon_sipara.png', label: 'پارے'),
    (asset: 'assets/icons/icon_mosque.jpg', label: 'نماز'),
    (asset: 'assets/icons/icon_more.png', label: 'مزید'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(
          top: BorderSide(
            color: AppColors.gold.withValues(alpha: isDark ? 0.35 : 0.45),
            width: 1.2,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.10),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        bottom: true,
        minimum: const EdgeInsets.only(bottom: 4),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 4, 4),
          child: Row(
            children: [
              ...List.generate(_tabs.length, (i) {
                final tab = _tabs[i];
                final isSelected = i == selectedIndex;
                return Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => onSelect(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? accentColor.withValues(alpha: isDark ? 0.28 : 0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: isSelected
                            ? Border.all(
                                color: accentColor.withValues(alpha: 0.45),
                                width: 1.1,
                              )
                            : null,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedScale(
                            scale: isSelected ? 1.12 : 0.96,
                            duration: const Duration(milliseconds: 200),
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: isSelected
                                    ? Border.all(color: AppColors.gold, width: 1.2)
                                    : null,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(
                                  tab.asset,
                                  width: 24,
                                  height: 24,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tab.label,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                              color: isSelected
                                  ? (isDark ? AppColors.goldLight : accentColor)
                                  : cs.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              // Slim Hide Bottom Bar Button
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: onHide,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: cs.onSurfaceVariant,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
