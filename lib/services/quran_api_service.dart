import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quran_models.dart';

class QuranApiService {
  static final Map<int, List<Ayah>> _memoryCache = {};

  static Future<List<Ayah>> fetchSurah(int surahNumber) async {
    if (_memoryCache.containsKey(surahNumber)) {
      return _memoryCache[surahNumber]!;
    }

    final cacheKey = 'noor_surah_cache_v1_$surahNumber';
    final prefs = await SharedPreferences.getInstance();
    final cachedRaw = prefs.getString(cacheKey);
    if (cachedRaw != null) {
      try {
        final decoded = jsonDecode(cachedRaw) as List;
        final ayahs = decoded
            .map((e) => Ayah.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (ayahs.isNotEmpty) {
          _memoryCache[surahNumber] = ayahs;
          return ayahs;
        }
      } catch (_) {}
    }

    final uri = Uri.parse(
      'https://api.alquran.cloud/v1/surah/$surahNumber/editions/quran-uthmani,ur.jalandhry,en.sahih',
    );
    final resp = await http.get(uri).timeout(const Duration(seconds: 15));
    if (resp.statusCode != 200) {
      throw Exception('Surah load failed (${resp.statusCode})');
    }

    final body = jsonDecode(resp.body) as Map<String, dynamic>;
    final editions = body['data'] as List;
    final arList = editions[0]['ayahs'] as List;
    final urList = editions.length > 1 ? editions[1]['ayahs'] as List : [];
    final enList = editions.length > 2 ? editions[2]['ayahs'] as List : [];

    final List<Ayah> ayahs = [];
    for (int i = 0; i < arList.length; i++) {
      final ar = arList[i] as Map<String, dynamic>;
      final urText = i < urList.length ? (urList[i]['text'] as String? ?? '') : '';
      final enText = i < enList.length ? (enList[i]['text'] as String? ?? '') : '';
      final sajdaRaw = ar['sajda'];
      final isSajda = sajdaRaw == true || (sajdaRaw is Map && sajdaRaw['obligatory'] == true);

      ayahs.add(Ayah(
        number: (ar['number'] as num?)?.toInt() ?? (i + 1),
        numberInSurah: (ar['numberInSurah'] as num?)?.toInt() ?? (i + 1),
        juz: (ar['juz'] as num?)?.toInt() ?? 1,
        textArabic: (ar['text'] as String? ?? '').trim(),
        translationUr: urText.trim(),
        translationEn: enText.trim(),
        sajda: isSajda,
      ));
    }

    _memoryCache[surahNumber] = ayahs;
    try {
      await prefs.setString(
        cacheKey,
        jsonEncode(ayahs.map((a) => a.toJson()).toList()),
      );
    } catch (_) {}

    return ayahs;
  }
}
