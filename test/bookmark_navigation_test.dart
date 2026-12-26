import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:noor_e_quran_flutter/models/quran_models.dart';
import 'package:noor_e_quran_flutter/services/app_state.dart';
import 'package:noor_e_quran_flutter/services/bookmark_resolver.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Canonical Bookmark Save, Restart & Exact Navigation Resolution', () {
    test(
      'Saving Juz 3 (Al-Baqarah 2:253), restarting AppState, and opening bookmark resolves exact target (never Juz 1)',
      () async {
        SharedPreferences.setMockInitialValues({});

        // 1. User saves bookmark while reading Juz 3, Surah Al-Baqarah (2), Ayah 253
        final firstSession = AppState();
        await firstSession.init();

        final saved = await firstSession.saveSiparaMarker(
          juzNumber: 3,
          surahNumber: 2,
          surahName: 'البقرة',
          ayahNumber: 253,
          mushafPage: 42,
          mode: 'juz',
          label: 'روزانہ تلاوت',
          color: 'gold',
        );

        expect(saved.id, isNotEmpty);
        expect(saved.juzNumber, 3);
        expect(saved.surahNumber, 2);
        expect(saved.ayahNumber, 253);
        expect(saved.mushafPage, 42);
        expect(saved.mode, 'juz');
        expect(saved.createdAt, greaterThan(0));
        expect(saved.updatedAt, greaterThanOrEqualTo(saved.createdAt));

        // 2. Simulate full app restart (new AppState instance reading SharedPreferences)
        final restartedSession = AppState();
        await restartedSession.init();

        expect(restartedSession.siparaMarkers.length, 1);
        final loaded = restartedSession.siparaMarkers.first;
        expect(loaded.id, saved.id);
        expect(loaded.juzNumber, 3);
        expect(loaded.surahNumber, 2);
        expect(loaded.ayahNumber, 253);
        expect(loaded.label, 'روزانہ تلاوت');

        // 3. Tapping the saved bookmark in "نشانیاں" tab resolves exact target
        restartedSession.openBookmark(loaded);

        final target = restartedSession.activeReaderTarget;
        expect(restartedSession.selectedTabIndex, 1); // Quran Reader tab
        expect(target.surahNumber, 2);
        expect(target.ayahNumber, 253);
        expect(target.juzNumber, 3); // NEVER Juz 1
        expect(target.highlightTarget, isTrue);
        expect(target.wasRepaired, isFalse);

        // 4. Verify exact flat list index inside QuranReaderScreen (0 = Header, 253 = Ayah 253)
        final baqarahAyahs = List.generate(
          286,
          (i) => Ayah(
            number: 7 + i + 1,
            numberInSurah: i + 1,
            juz: BookmarkResolver.exactJuzFor(2, i + 1),
            textArabic: 'آیت ${i + 1}',
            translationUr: '',
            translationEn: '',
          ),
        );
        final listIdx = BookmarkResolver.resolveReaderListIndex(
          baqarahAyahs,
          target,
        );
        expect(listIdx, 253);
        expect(baqarahAyahs[listIdx - 1].numberInSurah, 253);
        expect(baqarahAyahs[listIdx - 1].juz, 3);
      },
    );

    test('Legacy bookmark with wrong Juz or missing fields is auto-repaired on load', () async {
      final legacyJson = jsonEncode([
        {
          'id': '',
          'juzNumber': 1, // Corrupted legacy Juz for Al-Baqarah 253 (should be 3!)
          'surahNumber': 2,
          'surahName': '',
          'ayahNumber': 253,
          'label': 'روزانہ تلاوت',
          'color': 'gold',
          'updatedAt': 1700000000000,
        },
      ]);
      SharedPreferences.setMockInitialValues({
        'noor_flutter_sipara_markers_v1': legacyJson,
      });

      final appState = AppState();
      await appState.init();

      expect(appState.repairedLegacyBookmarksCount, 1);
      expect(appState.siparaMarkers.length, 1);
      final repaired = appState.siparaMarkers.first;
      expect(repaired.id, isNotEmpty);
      expect(repaired.surahNumber, 2);
      expect(repaired.ayahNumber, 253);
      expect(repaired.juzNumber, 3); // Repaired from 1 -> 3
      expect(repaired.surahName, 'البقرة');
      expect(repaired.mode, 'surah');
    });

    test('Resolution priority: exact (surah, ayah) > mushafPage > juzNumber start', () {
      // Exact (surah, ayah) wins even if juzNumber is mismatched
      final t1 = BookmarkResolver.resolveTarget(
        surahNumber: 2,
        ayahNumber: 253,
        juzNumber: 1,
      );
      expect(t1.surahNumber, 2);
      expect(t1.ayahNumber, 253);
      expect(t1.juzNumber, 3);
      expect(t1.wasRepaired, isTrue);

      // Fallback to juzNumber start ONLY when surah/ayah and mushafPage are missing
      final t2 = BookmarkResolver.resolveTarget(juzNumber: 3);
      expect(t2.surahNumber, 2);
      expect(t2.ayahNumber, 253);
      expect(t2.juzNumber, 3);
    });
  });
}
