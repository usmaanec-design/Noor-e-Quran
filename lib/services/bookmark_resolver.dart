import '../data/quran_metadata.dart';
import '../models/quran_models.dart';

/// Single Source of Truth for validating, repairing, and resolving Quran bookmarks
/// and deep-link navigation targets.
class BookmarkResolver {
  /// Returns the exact Juz (1..30) containing (surahNumber, ayahNumber)
  /// based on the canonical Juz boundaries in [kJuzList].
  static int exactJuzFor(int surahNumber, int ayahNumber) {
    final safeSurah = surahNumber.clamp(1, 114);
    final meta = getSurahMeta(safeSurah);
    final safeAyah = ayahNumber.clamp(1, meta.numberOfAyahs);

    for (final juz in kJuzList) {
      final afterStart = safeSurah > juz.startSurahNumber ||
          (safeSurah == juz.startSurahNumber && safeAyah >= juz.startAyahNumber);
      final beforeEnd = safeSurah < juz.endSurahNumber ||
          (safeSurah == juz.endSurahNumber && safeAyah <= juz.endAyahNumber);
      if (afterStart && beforeEnd) {
        return juz.juzNumber;
      }
    }
    return meta.juzStart.clamp(1, 30);
  }

  /// Validates bounds in debug mode and returns a canonical [QuranNavigationTarget].
  /// Priority order:
  ///   a) Exact (surahNumber, ayahNumber)
  ///   b) Fallback to mushafPage (1..604) if surah/ayah are missing
  ///   c) Fallback to juzNumber start ONLY if surah/ayah and mushafPage are missing
  static QuranNavigationTarget resolveTarget({
    int? surahNumber,
    int? ayahNumber,
    int? juzNumber,
    int? mushafPage,
    String mode = 'surah',
    String? bookmarkId,
    bool highlightTarget = false,
    bool wasRepaired = false,
    int nonce = 0,
  }) {
    int resolvedSurah;
    int resolvedAyah;
    int resolvedJuz;
    bool repaired = wasRepaired;

    if (surahNumber != null && surahNumber >= 1 && surahNumber <= 114) {
      resolvedSurah = surahNumber;
      final meta = getSurahMeta(resolvedSurah);
      final rawAyah = ayahNumber ?? 1;
      resolvedAyah = rawAyah.clamp(1, meta.numberOfAyahs);
      if (rawAyah != resolvedAyah) repaired = true;
      resolvedJuz = exactJuzFor(resolvedSurah, resolvedAyah);
      if (juzNumber != null && juzNumber != resolvedJuz) {
        repaired = true;
      }
    } else if (mushafPage != null && mushafPage >= 1 && mushafPage <= 604) {
      // Approximate Juz from standard 604-page Madani Mushaf (~20 pages/Juz)
      final approxJuz = (((mushafPage - 1) ~/ 20) + 1).clamp(1, 30);
      final juzMeta = kJuzList.firstWhere(
        (j) => j.juzNumber == approxJuz,
        orElse: () => kJuzList.first,
      );
      resolvedSurah = juzMeta.startSurahNumber;
      resolvedAyah = juzMeta.startAyahNumber;
      resolvedJuz = juzMeta.juzNumber;
      repaired = true;
    } else if (juzNumber != null && juzNumber >= 1 && juzNumber <= 30) {
      final juzMeta = kJuzList.firstWhere(
        (j) => j.juzNumber == juzNumber,
        orElse: () => kJuzList.first,
      );
      resolvedSurah = juzMeta.startSurahNumber;
      resolvedAyah = juzMeta.startAyahNumber;
      resolvedJuz = juzMeta.juzNumber;
    } else {
      resolvedSurah = 1;
      resolvedAyah = 1;
      resolvedJuz = 1;
      repaired = true;
    }

    final meta = getSurahMeta(resolvedSurah);
    assert(resolvedJuz >= 1 && resolvedJuz <= 30, 'Invalid Juz: $resolvedJuz');
    assert(resolvedSurah >= 1 && resolvedSurah <= 114, 'Invalid Surah: $resolvedSurah');
    assert(
      resolvedAyah >= 1 && resolvedAyah <= meta.numberOfAyahs,
      'Invalid Ayah $resolvedAyah for Surah $resolvedSurah (max ${meta.numberOfAyahs})',
    );

    final safeMode = (mode == 'juz' || mode == 'surah' || mode == 'mushaf')
        ? mode
        : 'surah';

    return QuranNavigationTarget(
      surahNumber: resolvedSurah,
      ayahNumber: resolvedAyah,
      juzNumber: resolvedJuz,
      mushafPage: mushafPage?.clamp(1, 604),
      mode: safeMode,
      bookmarkId: bookmarkId,
      highlightTarget: highlightTarget,
      wasRepaired: repaired,
      nonce: nonce,
    );
  }

  /// Validates and repairs a persisted or legacy bookmark JSON map.
  /// Returns the canonical [SiparaMarker] plus whether any field had to be repaired.
  static ({SiparaMarker marker, bool repaired}) validateAndRepairJson(
    Map<String, dynamic> json,
  ) {
    bool repaired = false;
    final now = DateTime.now().millisecondsSinceEpoch;

    String id = (json['id'] as String? ?? '').trim();
    if (id.isEmpty) {
      id = 'mk_repaired_${now}_${json.hashCode}';
      repaired = true;
    }

    final rawSurah = (json['surahNumber'] as num?)?.toInt();
    final rawAyah = (json['ayahNumber'] as num?)?.toInt();
    final rawJuz = (json['juzNumber'] as num?)?.toInt();
    final rawPage = (json['mushafPage'] as num?)?.toInt();

    final target = resolveTarget(
      surahNumber: rawSurah,
      ayahNumber: rawAyah,
      juzNumber: rawJuz,
      mushafPage: rawPage,
      mode: (json['mode'] as String?) ?? 'surah',
      bookmarkId: id,
    );

    if (rawSurah != target.surahNumber ||
        rawAyah != target.ayahNumber ||
        rawJuz != target.juzNumber) {
      repaired = true;
    }

    final meta = getSurahMeta(target.surahNumber);
    String surahName = (json['surahName'] as String? ?? '').trim();
    if (surahName.isEmpty) {
      surahName = meta.nameAr;
      repaired = true;
    }

    final rawUpdated = (json['updatedAt'] as num?)?.toInt() ?? 0;
    final updatedAt = rawUpdated > 0 ? rawUpdated : now;
    final rawCreated = (json['createdAt'] as num?)?.toInt() ?? 0;
    final createdAt = rawCreated > 0 ? rawCreated : updatedAt;

    final rawMode = (json['mode'] as String?) ?? '';
    final mode = (rawMode == 'juz' || rawMode == 'surah' || rawMode == 'mushaf')
        ? rawMode
        : 'surah';

    final marker = SiparaMarker(
      id: id,
      juzNumber: target.juzNumber,
      surahNumber: target.surahNumber,
      surahName: surahName,
      ayahNumber: target.ayahNumber,
      mushafPage: target.mushafPage,
      mode: mode,
      label: (json['label'] as String? ?? 'روزانہ تلاوت').trim().isEmpty
          ? 'روزانہ تلاوت'
          : (json['label'] as String).trim(),
      color: (json['color'] as String?) ?? 'gold',
      createdAt: createdAt,
      updatedAt: updatedAt,
    );

    return (marker: marker, repaired: repaired);
  }

  /// Resolves the exact flat list index inside QuranReaderScreen's ScrollablePositionedList
  /// (index 0 = Surah Bismillah Header, index 1..N = ayahs[index - 1]).
  static int resolveReaderListIndex(
    List<Ayah> ayahs,
    QuranNavigationTarget target,
  ) {
    if (ayahs.isEmpty) return 0;

    // a) Exact (surahNumber, ayahNumber) match
    final exactIdx = ayahs.indexWhere((a) => a.numberInSurah == target.ayahNumber);
    if (exactIdx >= 0) {
      return target.ayahNumber <= 1 ? 0 : exactIdx + 1;
    }

    // b) Fallback to Juz start inside this Surah if ayahNumber wasn't found
    final juzIdx = ayahs.indexWhere((a) => a.juz == target.juzNumber);
    if (juzIdx >= 0) {
      return juzIdx + 1;
    }

    return 0;
  }
}
