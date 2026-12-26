import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/quran_metadata.dart';
import '../models/quran_models.dart';
import 'bookmark_resolver.dart';
import 'notification_sync_service.dart';

class AppState extends ChangeNotifier {
  static const _kSettingsKey = 'noor_flutter_settings_v1';
  static const _kMarkersKey = 'noor_flutter_sipara_markers_v1';
  static const _kFavSurahsKey = 'noor_flutter_fav_surahs_v1';
  static const _kFavSiparasKey = 'noor_flutter_fav_siparas_v1';
  static const _kFavAyahsKey = 'noor_flutter_fav_ayahs_v1';
  static const _kLastReadKey = 'noor_flutter_last_read_v1';
  static const _kPrayerHistoryKey = 'noor_flutter_prayer_history_v1';
  static const _kTasbeehCountKey = 'noor_flutter_tasbeeh_count_v1';
  static const _kTasbeehLifetimeKey = 'noor_flutter_tasbeeh_lifetime_v1';
  static const _kTasbeehTargetKey = 'noor_flutter_tasbeeh_target_v1';
  static const _kTasbeehDhikrKey = 'noor_flutter_tasbeeh_dhikr_v1';
  static const _kTasbeehCustomListKey = 'noor_flutter_tasbeeh_custom_list_v1';
  static const _kTasbeehHistoryKey = 'noor_flutter_tasbeeh_history_v1';
  static const _kTasbeehSoundKey = 'noor_flutter_tasbeeh_sound_v1';
  static const _kFocusBtnVisibleKey = 'noor_flutter_focus_btn_visible_v1';
  static const _kFocusTapToggleKey = 'noor_flutter_focus_tap_toggle_v1';
  static const _kFocusHideAyahIconsKey = 'noor_flutter_focus_hide_ayah_icons_v1';
  static const _kFocusRememberPosKey = 'noor_flutter_focus_remember_pos_v1';
  static const _kFocusBtnRightKey = 'noor_flutter_focus_btn_right_v1';
  static const _kFocusBtnYKey = 'noor_flutter_focus_btn_y_v1';
  static const _kDownloadedSurahsKey = 'noor_flutter_downloaded_surahs_v1';
  static const _kCommunityDuasKey = 'noor_flutter_community_duas_v1';
  static const _kUsmanAmeenCountKey = 'noor_flutter_usman_ameen_v1';
  static const _kUsmanAmeenDoneKey = 'noor_flutter_usman_ameen_done_v1';
  static const _kQuranMinutesWeekKey = 'noor_flutter_quran_min_week_v1';
  static const _kQuranMinutesLifeKey = 'noor_flutter_quran_min_life_v1';

  SharedPreferences? _prefs;
  AppSettings _settings = const AppSettings();
  List<SiparaMarker> _siparaMarkers = [];
  List<int> _favoriteSurahs = [];
  List<int> _favoriteSiparas = [];
  List<FavoriteAyah> _favoriteAyahs = [];
  Map<String, Map<String, bool>> _prayerHistory = {}; // 'YYYY-MM-DD' -> {'Fajr': true, ...}
  int _tasbeehCount = 0;
  int _tasbeehLifetime = 0;
  int _tasbeehTarget = 33;
  int _tasbeehDhikrIndex = 0;
  bool _tasbeehSoundEnabled = true;
  List<Map<String, dynamic>> _customTasbeehs = [];
  List<Map<String, dynamic>> _tasbeehHistory = [];
  // Khushoo / Focus Mode state & preferences
  bool _isFocusMode = false;
  bool _focusButtonVisible = true;
  bool _focusTapToToggle = true;
  bool _focusHideAyahActions = true;
  bool _focusRememberPosition = true;
  bool _focusButtonOnRight = true;
  double _focusButtonYFraction = 0.72;
  Set<int> _downloadedSurahs = {};
  List<Map<String, dynamic>> _communityDuas = [];
  int _usmanAmeenCount = 128;
  bool _hasSaidAmeenForUsman = false;
  int _quranMinutesThisWeek = 15;
  int _quranMinutesLifetime = 15;
  LastReadPosition _lastRead = const LastReadPosition(
    surahNumber: 1,
    ayahNumber: 1,
    surahName: 'الفاتحة',
    juzNumber: 1,
  );

  // Navigation callback hooks so any screen can open a Surah/Ayah cleanly
  int _selectedTabIndex = 0;
  int _activeSurahNumber = 1;
  int _activeAyahNumber = 1;
  int _readerNavNonce = 0;
  QuranNavigationTarget _activeReaderTarget = const QuranNavigationTarget(
    surahNumber: 1,
    ayahNumber: 1,
    juzNumber: 1,
  );
  int _repairedLegacyBookmarksCount = 0;

  AppSettings get settings => _settings;
  List<SiparaMarker> get siparaMarkers => List.unmodifiable(_siparaMarkers);
  List<int> get favoriteSurahs => List.unmodifiable(_favoriteSurahs);
  List<int> get favoriteSiparas => List.unmodifiable(_favoriteSiparas);
  List<FavoriteAyah> get favoriteAyahs => List.unmodifiable(_favoriteAyahs);
  Map<String, Map<String, bool>> get prayerHistory => _prayerHistory;
  int get tasbeehCount => _tasbeehCount;
  int get tasbeehLifetime => _tasbeehLifetime;
  int get tasbeehTarget => _tasbeehTarget;
  int get tasbeehDhikrIndex => _tasbeehDhikrIndex;
  bool get tasbeehSoundEnabled => _tasbeehSoundEnabled;
  List<Map<String, dynamic>> get customTasbeehs => List.unmodifiable(_customTasbeehs);
  List<Map<String, dynamic>> get tasbeehHistory => List.unmodifiable(_tasbeehHistory);
  bool get isFocusMode => _isFocusMode;
  bool get focusButtonVisible => _focusButtonVisible;
  bool get focusTapToToggle => _focusTapToToggle;
  bool get focusHideAyahActions => _focusHideAyahActions;
  bool get focusRememberPosition => _focusRememberPosition;
  bool get focusButtonOnRight => _focusButtonOnRight;
  double get focusButtonYFraction => _focusButtonYFraction;
  Set<int> get downloadedSurahs => Set.unmodifiable(_downloadedSurahs);
  List<Map<String, dynamic>> get communityDuas => List.unmodifiable(_communityDuas);
  int get usmanAmeenCount => _usmanAmeenCount;
  bool get hasSaidAmeenForUsman => _hasSaidAmeenForUsman;
  int get quranMinutesThisWeek => _quranMinutesThisWeek;
  int get quranMinutesLifetime => _quranMinutesLifetime;
  LastReadPosition get lastRead => _lastRead;
  int get selectedTabIndex => _selectedTabIndex;
  int get activeSurahNumber => _activeSurahNumber;
  int get activeAyahNumber => _activeAyahNumber;
  int get readerNavNonce => _readerNavNonce;
  QuranNavigationTarget get activeReaderTarget => _activeReaderTarget;
  int get repairedLegacyBookmarksCount => _repairedLegacyBookmarksCount;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _loadAll();
    notifyListeners();
    // Activate and schedule all native Android Azan & general notifications on startup
    NotificationSyncService.syncAlarms(_settings);
  }

  void _loadAll() {
    final p = _prefs;
    if (p == null) return;

    try {
      final rawSettings = p.getString(_kSettingsKey);
      if (rawSettings != null) {
        _settings = AppSettings.fromJson(jsonDecode(rawSettings));
      }
    } catch (_) {}

    try {
      final rawMarkers = p.getString(_kMarkersKey);
      if (rawMarkers != null) {
        final list = jsonDecode(rawMarkers) as List;
        int repairedCount = 0;
        final migrated = <SiparaMarker>[];
        for (final item in list) {
          if (item is Map) {
            final res = BookmarkResolver.validateAndRepairJson(
              Map<String, dynamic>.from(item),
            );
            migrated.add(res.marker);
            if (res.repaired) repairedCount++;
          }
        }
        _siparaMarkers = migrated;
        _repairedLegacyBookmarksCount = repairedCount;
        if (repairedCount > 0) {
          p.setString(
            _kMarkersKey,
            jsonEncode(_siparaMarkers.map((m) => m.toJson()).toList()),
          );
        }
      }
    } catch (_) {}

    try {
      final rawSurahs = p.getStringList(_kFavSurahsKey);
      if (rawSurahs != null) {
        _favoriteSurahs = rawSurahs.map(int.parse).toList();
      }
    } catch (_) {}

    try {
      final rawSiparas = p.getStringList(_kFavSiparasKey);
      if (rawSiparas != null) {
        _favoriteSiparas = rawSiparas.map(int.parse).toList();
      }
    } catch (_) {}

    try {
      final rawAyahs = p.getString(_kFavAyahsKey);
      if (rawAyahs != null) {
        final list = jsonDecode(rawAyahs) as List;
        _favoriteAyahs = list
            .map((e) => FavoriteAyah.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (_) {}

    try {
      final rawLast = p.getString(_kLastReadKey);
      if (rawLast != null) {
        _lastRead = LastReadPosition.fromJson(jsonDecode(rawLast));
        _activeSurahNumber = _lastRead.surahNumber;
        _activeAyahNumber = _lastRead.ayahNumber;
        _activeReaderTarget = BookmarkResolver.resolveTarget(
          surahNumber: _lastRead.surahNumber,
          ayahNumber: _lastRead.ayahNumber,
          juzNumber: _lastRead.juzNumber,
        );
      }
    } catch (_) {}

    try {
      final rawHist = p.getString(_kPrayerHistoryKey);
      if (rawHist != null) {
        final decoded = jsonDecode(rawHist) as Map<String, dynamic>;
        _prayerHistory = decoded.map((day, val) {
          final inner = Map<String, dynamic>.from(val as Map);
          return MapEntry(day, inner.map((k, v) => MapEntry(k, v == true)));
        });
      }
    } catch (_) {}

    _tasbeehCount = p.getInt(_kTasbeehCountKey) ?? 0;
    _tasbeehLifetime = p.getInt(_kTasbeehLifetimeKey) ?? 0;
    _tasbeehTarget = p.getInt(_kTasbeehTargetKey) ?? 33;
    _tasbeehDhikrIndex = p.getInt(_kTasbeehDhikrKey) ?? 0;
    _tasbeehSoundEnabled = p.getBool(_kTasbeehSoundKey) ?? true;
    _focusButtonVisible = p.getBool(_kFocusBtnVisibleKey) ?? true;
    _focusTapToToggle = p.getBool(_kFocusTapToggleKey) ?? true;
    _focusHideAyahActions = p.getBool(_kFocusHideAyahIconsKey) ?? true;
    _focusRememberPosition = p.getBool(_kFocusRememberPosKey) ?? true;
    _focusButtonOnRight = p.getBool(_kFocusBtnRightKey) ?? true;
    _focusButtonYFraction =
        (p.getDouble(_kFocusBtnYKey) ?? 0.72).clamp(0.12, 0.88);
    try {
      final rawCustom = p.getString(_kTasbeehCustomListKey);
      if (rawCustom != null) {
        final decoded = jsonDecode(rawCustom) as List;
        _customTasbeehs = decoded
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      }
    } catch (_) {}
    try {
      final rawHistory = p.getString(_kTasbeehHistoryKey);
      if (rawHistory != null) {
        final decoded = jsonDecode(rawHistory) as List;
        _tasbeehHistory = decoded
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      }
    } catch (_) {}
    final rawDl = p.getStringList(_kDownloadedSurahsKey);
    if (rawDl != null) {
      _downloadedSurahs = rawDl.map(int.parse).toSet();
    }
    _usmanAmeenCount = p.getInt(_kUsmanAmeenCountKey) ?? 128;
    _hasSaidAmeenForUsman = p.getBool(_kUsmanAmeenDoneKey) ?? false;
    _quranMinutesThisWeek = p.getInt(_kQuranMinutesWeekKey) ?? 15;
    _quranMinutesLifetime = p.getInt(_kQuranMinutesLifeKey) ?? 15;
    try {
      final rawDuas = p.getString(_kCommunityDuasKey);
      if (rawDuas != null) {
        final decoded = jsonDecode(rawDuas) as List;
        final cutoffMs = DateTime.now()
            .subtract(const Duration(days: 7))
            .millisecondsSinceEpoch;
        // Auto-expire any Dua older than 1 week (7 days) — keep only real recent Duas
        _communityDuas = decoded
            .map((e) => Map<String, dynamic>.from(e as Map))
            .where((d) {
              final created = (d['createdAt'] as num?)?.toInt() ?? 0;
              return created >= cutoffMs;
            })
            .toList();
        if (_communityDuas.length != decoded.length) {
          p.setString(_kCommunityDuasKey, jsonEncode(_communityDuas));
        }
      }
    } catch (_) {}
  }

  void setTab(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void openSurahAyah(
    int surahNumber, {
    int ayahNumber = 1,
    int? juzNumber,
    int? mushafPage,
    String mode = 'surah',
    String? bookmarkId,
    bool highlightTarget = false,
  }) {
    _readerNavNonce++;
    final target = BookmarkResolver.resolveTarget(
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
      juzNumber: juzNumber,
      mushafPage: mushafPage,
      mode: mode,
      bookmarkId: bookmarkId,
      highlightTarget: highlightTarget,
      nonce: _readerNavNonce,
    );
    _activeSurahNumber = target.surahNumber;
    _activeAyahNumber = target.ayahNumber;
    _activeReaderTarget = target;
    _selectedTabIndex = 1; // Quran Reader tab
    notifyListeners();
  }

  /// Opens a saved bookmark directly via canonical [QuranNavigationTarget].
  void openBookmark(SiparaMarker marker) {
    _readerNavNonce++;
    final repaired = BookmarkResolver.validateAndRepairJson(marker.toJson());
    final canonical = repaired.marker;
    final target = BookmarkResolver.resolveTarget(
      surahNumber: canonical.surahNumber,
      ayahNumber: canonical.ayahNumber,
      juzNumber: canonical.juzNumber,
      mushafPage: canonical.mushafPage,
      mode: canonical.mode,
      bookmarkId: canonical.id,
      highlightTarget: true,
      wasRepaired: repaired.repaired,
      nonce: _readerNavNonce,
    );
    _activeSurahNumber = target.surahNumber;
    _activeAyahNumber = target.ayahNumber;
    _activeReaderTarget = target;
    _selectedTabIndex = 1;
    notifyListeners();
  }

  void clearRepairedBookmarksFlag() {
    _repairedLegacyBookmarksCount = 0;
  }

  Future<void> updateSettings(AppSettings next) async {
    _settings = next;
    notifyListeners();
    await _prefs?.setString(_kSettingsKey, jsonEncode(next.toJson()));
    // Re-sync native Android alarms immediately whenever settings change
    NotificationSyncService.syncAlarms(next);
  }

  Future<void> saveLastRead(LastReadPosition pos) async {
    _lastRead = pos;
    notifyListeners();
    await _prefs?.setString(_kLastReadKey, jsonEncode(pos.toJson()));
  }

  // Per-Sipara Markers (Nishaniyan)
  List<SiparaMarker> markersForJuz(int juzNumber) =>
      _siparaMarkers.where((m) => m.juzNumber == juzNumber).toList();

  Future<SiparaMarker> saveSiparaMarker({
    String? id,
    required int juzNumber,
    required int surahNumber,
    required String surahName,
    required int ayahNumber,
    int? mushafPage,
    String mode = 'surah',
    required String label,
    required String color,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final resolved = BookmarkResolver.resolveTarget(
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
      juzNumber: juzNumber,
      mushafPage: mushafPage,
      mode: mode,
    );
    final meta = getSurahMeta(resolved.surahNumber);
    final existingIdx = id != null
        ? _siparaMarkers.indexWhere((m) => m.id == id)
        : -1;
    final createdAt = existingIdx >= 0
        ? _siparaMarkers[existingIdx].createdAt
        : now;

    final marker = SiparaMarker(
      id: id ?? 'm_${resolved.juzNumber}_${resolved.surahNumber}_${resolved.ayahNumber}_$now',
      juzNumber: resolved.juzNumber,
      surahNumber: resolved.surahNumber,
      surahName: surahName.trim().isEmpty ? meta.nameAr : surahName.trim(),
      ayahNumber: resolved.ayahNumber,
      mushafPage: resolved.mushafPage,
      mode: resolved.mode,
      label: label.trim().isEmpty ? 'روزانہ تلاوت' : label.trim(),
      color: color,
      createdAt: createdAt,
      updatedAt: now,
    );
    final idx = _siparaMarkers.indexWhere((m) => m.id == marker.id);
    if (idx >= 0) {
      _siparaMarkers[idx] = marker;
    } else {
      _siparaMarkers.insert(0, marker);
    }
    notifyListeners();
    await _prefs?.setString(
      _kMarkersKey,
      jsonEncode(_siparaMarkers.map((m) => m.toJson()).toList()),
    );
    return marker;
  }

  Future<void> deleteSiparaMarker(String id) async {
    _siparaMarkers.removeWhere((m) => m.id == id);
    notifyListeners();
    await _prefs?.setString(
      _kMarkersKey,
      jsonEncode(_siparaMarkers.map((m) => m.toJson()).toList()),
    );
  }

  // Favorites: Surahs
  bool isFavoriteSurah(int surahNumber) => _favoriteSurahs.contains(surahNumber);

  Future<bool> toggleFavoriteSurah(int surahNumber) async {
    bool added;
    if (_favoriteSurahs.contains(surahNumber)) {
      _favoriteSurahs.remove(surahNumber);
      added = false;
    } else {
      _favoriteSurahs.insert(0, surahNumber);
      added = true;
    }
    notifyListeners();
    await _prefs?.setStringList(
      _kFavSurahsKey,
      _favoriteSurahs.map((e) => e.toString()).toList(),
    );
    return added;
  }

  // Favorites: Siparas
  bool isFavoriteSipara(int juzNumber) => _favoriteSiparas.contains(juzNumber);

  Future<bool> toggleFavoriteSipara(int juzNumber) async {
    bool added;
    if (_favoriteSiparas.contains(juzNumber)) {
      _favoriteSiparas.remove(juzNumber);
      added = false;
    } else {
      _favoriteSiparas.insert(0, juzNumber);
      added = true;
    }
    notifyListeners();
    await _prefs?.setStringList(
      _kFavSiparasKey,
      _favoriteSiparas.map((e) => e.toString()).toList(),
    );
    return added;
  }

  // Favorites: Ayahs
  bool isFavoriteAyah(int surahNumber, int ayahNumber) =>
      _favoriteAyahs.any((a) => a.surahNumber == surahNumber && a.ayahNumber == ayahNumber);

  Future<bool> toggleFavoriteAyah(FavoriteAyah ayah) async {
    final idx = _favoriteAyahs.indexWhere((a) => a.key == ayah.key);
    bool added;
    if (idx >= 0) {
      _favoriteAyahs.removeAt(idx);
      added = false;
    } else {
      _favoriteAyahs.insert(0, ayah);
      added = true;
    }
    notifyListeners();
    await _prefs?.setString(
      _kFavAyahsKey,
      jsonEncode(_favoriteAyahs.map((e) => e.toJson()).toList()),
    );
    return added;
  }

  // Namaz History Tracking (Daily, Monthly, Yearly)
  static String dateKey(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  bool? getPrayerStatus(DateTime date, String prayerKey) {
    final day = _prayerHistory[dateKey(date)];
    if (day == null || !day.containsKey(prayerKey)) return null;
    return day[prayerKey];
  }

  Future<void> setPrayerStatus(DateTime date, String prayerKey, bool prayed) async {
    final key = dateKey(date);
    final day = Map<String, bool>.from(_prayerHistory[key] ?? {});
    day[prayerKey] = prayed;
    _prayerHistory[key] = day;
    notifyListeners();
    await _prefs?.setString(_kPrayerHistoryKey, jsonEncode(_prayerHistory));
  }

  ({int prayed, int missed, int totalPossible}) getMonthPrayerStats(int year, int month) {
    final prefix = '$year-${month.toString().padLeft(2, '0')}-';
    int prayed = 0;
    int missed = 0;
    _prayerHistory.forEach((day, map) {
      if (day.startsWith(prefix)) {
        map.forEach((_, val) {
          if (val) {
            prayed++;
          } else {
            missed++;
          }
        });
      }
    });
    final daysInMonth = DateTime(year, month + 1, 0).day;
    return (prayed: prayed, missed: missed, totalPossible: daysInMonth * 5);
  }

  ({int prayed, int missed, int totalPossible}) getYearPrayerStats(int year) {
    final prefix = '$year-';
    int prayed = 0;
    int missed = 0;
    _prayerHistory.forEach((day, map) {
      if (day.startsWith(prefix)) {
        map.forEach((_, val) {
          if (val) {
            prayed++;
          } else {
            missed++;
          }
        });
      }
    });
    return (prayed: prayed, missed: missed, totalPossible: 365 * 5);
  }

  // Tasbeeh Counter
  Future<bool> incrementTasbeeh({bool stopAtTarget = false}) async {
    if (stopAtTarget && _tasbeehCount >= _tasbeehTarget) {
      return false;
    }
    _tasbeehCount++;
    _tasbeehLifetime++;
    bool reachedTarget = false;
    if (stopAtTarget) {
      if (_tasbeehCount >= _tasbeehTarget) {
        _tasbeehCount = _tasbeehTarget;
        reachedTarget = true;
      }
    } else {
      if (_tasbeehCount == _tasbeehTarget) {
        reachedTarget = true;
      } else if (_tasbeehCount > _tasbeehTarget) {
        _tasbeehCount = 1;
      }
    }
    notifyListeners();
    await _prefs?.setInt(_kTasbeehCountKey, _tasbeehCount);
    await _prefs?.setInt(_kTasbeehLifetimeKey, _tasbeehLifetime);
    return reachedTarget;
  }

  Future<void> resetTasbeeh() async {
    _tasbeehCount = 0;
    notifyListeners();
    await _prefs?.setInt(_kTasbeehCountKey, 0);
  }

  Future<void> setTasbeehTarget(int target) async {
    final safeTarget = target.clamp(1, 100000);
    _tasbeehTarget = safeTarget;
    if (_tasbeehCount > safeTarget) _tasbeehCount = safeTarget;
    notifyListeners();
    await _prefs?.setInt(_kTasbeehTargetKey, safeTarget);
    await _prefs?.setInt(_kTasbeehCountKey, _tasbeehCount);
  }

  Future<void> setTasbeehDhikr(int index, {int? targetOverride}) async {
    _tasbeehDhikrIndex = index;
    _tasbeehCount = 0;
    if (targetOverride != null && targetOverride > 0) {
      _tasbeehTarget = targetOverride.clamp(1, 100000);
      await _prefs?.setInt(_kTasbeehTargetKey, _tasbeehTarget);
    }
    notifyListeners();
    await _prefs?.setInt(_kTasbeehDhikrKey, index);
    await _prefs?.setInt(_kTasbeehCountKey, 0);
  }

  Future<void> setTasbeehSoundEnabled(bool enabled) async {
    _tasbeehSoundEnabled = enabled;
    notifyListeners();
    await _prefs?.setBool(_kTasbeehSoundKey, enabled);
  }

  Future<void> addCustomTasbeeh({
    required String title,
    String subtitle = '',
    int target = 33,
  }) async {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return;
    final entry = <String, dynamic>{
      'id': 'ct_${DateTime.now().millisecondsSinceEpoch}',
      'title': cleanTitle,
      'subtitle': subtitle.trim(),
      'target': target.clamp(1, 100000),
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    };
    _customTasbeehs.add(entry);
    notifyListeners();
    await _prefs?.setString(_kTasbeehCustomListKey, jsonEncode(_customTasbeehs));
  }

  Future<void> deleteCustomTasbeeh(String id) async {
    _customTasbeehs.removeWhere((e) => e['id'] == id);
    notifyListeners();
    await _prefs?.setString(_kTasbeehCustomListKey, jsonEncode(_customTasbeehs));
  }

  Future<void> addTasbeehHistory({
    required String zikr,
    required int count,
    required int target,
    required bool completed,
  }) async {
    if (count <= 0) return;
    final entry = <String, dynamic>{
      'id': 'th_${DateTime.now().millisecondsSinceEpoch}',
      'zikr': zikr,
      'count': count,
      'target': target,
      'completed': completed,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    _tasbeehHistory.insert(0, entry);
    if (_tasbeehHistory.length > 200) {
      _tasbeehHistory = _tasbeehHistory.sublist(0, 200);
    }
    notifyListeners();
    await _prefs?.setString(_kTasbeehHistoryKey, jsonEncode(_tasbeehHistory));
  }

  Future<void> deleteTasbeehHistory(String id) async {
    _tasbeehHistory.removeWhere((e) => e['id'] == id);
    notifyListeners();
    await _prefs?.setString(_kTasbeehHistoryKey, jsonEncode(_tasbeehHistory));
  }

  Future<void> clearTasbeehHistory() async {
    _tasbeehHistory.clear();
    notifyListeners();
    await _prefs?.setString(_kTasbeehHistoryKey, jsonEncode(_tasbeehHistory));
  }

  // Khushoo / Focus Mode Controls
  Future<void> setFocusMode(bool enabled) async {
    if (_isFocusMode == enabled) return;
    _isFocusMode = enabled;
    notifyListeners();
    if (!kIsWeb) {
      try {
        await SystemChrome.setEnabledSystemUIMode(
          enabled ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
        );
      } catch (_) {}
    }
  }

  Future<void> toggleFocusMode() => setFocusMode(!_isFocusMode);

  Future<void> setFocusButtonVisible(bool visible) async {
    _focusButtonVisible = visible;
    if (!visible && _isFocusMode) {
      await setFocusMode(false);
    } else {
      notifyListeners();
    }
    await _prefs?.setBool(_kFocusBtnVisibleKey, visible);
  }

  Future<void> setFocusTapToToggle(bool enabled) async {
    _focusTapToToggle = enabled;
    notifyListeners();
    await _prefs?.setBool(_kFocusTapToggleKey, enabled);
  }

  Future<void> setFocusHideAyahActions(bool hide) async {
    _focusHideAyahActions = hide;
    notifyListeners();
    await _prefs?.setBool(_kFocusHideAyahIconsKey, hide);
  }

  Future<void> setFocusRememberPosition(bool remember) async {
    _focusRememberPosition = remember;
    notifyListeners();
    await _prefs?.setBool(_kFocusRememberPosKey, remember);
  }

  Future<void> saveFocusButtonPosition({
    required bool onRightEdge,
    required double yFraction,
  }) async {
    _focusButtonOnRight = onRightEdge;
    _focusButtonYFraction = yFraction.clamp(0.12, 0.88);
    notifyListeners();
    if (_focusRememberPosition) {
      await _prefs?.setBool(_kFocusBtnRightKey, _focusButtonOnRight);
      await _prefs?.setDouble(_kFocusBtnYKey, _focusButtonYFraction);
    }
  }

  Future<void> resetFocusButtonPosition() async {
    _focusButtonOnRight = true;
    _focusButtonYFraction = 0.72;
    notifyListeners();
    await _prefs?.setBool(_kFocusBtnRightKey, true);
    await _prefs?.setDouble(_kFocusBtnYKey, 0.72);
  }

  // Offline Surah Cache Tracking
  Future<void> markSurahDownloaded(int surahNumber) async {
    _downloadedSurahs.add(surahNumber);
    notifyListeners();
    await _prefs?.setStringList(
      _kDownloadedSurahsKey,
      _downloadedSurahs.map((e) => e.toString()).toList(),
    );
  }

  // Community Dua Requests + Fixed Usman Dua Ameen Counter
  Future<void> toggleUsmanAmeen() async {
    if (_hasSaidAmeenForUsman) return;
    _hasSaidAmeenForUsman = true;
    _usmanAmeenCount++;
    notifyListeners();
    await _prefs?.setInt(_kUsmanAmeenCountKey, _usmanAmeenCount);
    await _prefs?.setBool(_kUsmanAmeenDoneKey, true);
  }

  Future<void> addCommunityDua(String name, String text) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final entry = <String, dynamic>{
      'id': 'dua_$nowMs',
      'name': name.trim().isEmpty ? 'اللہ کا بندہ' : name.trim(),
      'text': text.trim(),
      'ameenCount': 1,
      'saidAmeen': true,
      'createdAt': nowMs,
      'time': 'ابھی',
    };
    _communityDuas.insert(0, entry);
    notifyListeners();
    await _prefs?.setString(_kCommunityDuasKey, jsonEncode(_communityDuas));
  }

  Future<void> deleteCommunityDua(String id) async {
    _communityDuas.removeWhere((d) => d['id'] == id);
    notifyListeners();
    await _prefs?.setString(_kCommunityDuasKey, jsonEncode(_communityDuas));
  }

  Future<void> clearAllCommunityDuas() async {
    _communityDuas.clear();
    notifyListeners();
    await _prefs?.setString(_kCommunityDuasKey, '[]');
  }

  Future<void> addQuranReadingMinutes(int mins) async {
    _quranMinutesThisWeek += mins;
    _quranMinutesLifetime += mins;
    notifyListeners();
    await _prefs?.setInt(_kQuranMinutesWeekKey, _quranMinutesThisWeek);
    await _prefs?.setInt(_kQuranMinutesLifeKey, _quranMinutesLifetime);
  }

  Future<void> sayAmeenForDua(String id) async {
    final idx = _communityDuas.indexWhere((d) => d['id'] == id);
    if (idx < 0) return;
    if (_communityDuas[idx]['saidAmeen'] == true) return;
    _communityDuas[idx]['saidAmeen'] = true;
    _communityDuas[idx]['ameenCount'] = ((_communityDuas[idx]['ameenCount'] as num?)?.toInt() ?? 0) + 1;
    notifyListeners();
    await _prefs?.setString(_kCommunityDuasKey, jsonEncode(_communityDuas));
  }
}
