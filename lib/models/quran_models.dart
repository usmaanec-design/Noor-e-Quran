import '../theme/app_theme.dart';

class SurahMeta {
  final int number;
  final String nameAr;
  final String englishName;
  final String englishTranslation;
  final int numberOfAyahs;
  final String revelationType; // Meccan | Medinan
  final int juzStart;
  final int juzEnd;

  const SurahMeta({
    required this.number,
    required this.nameAr,
    required this.englishName,
    required this.englishTranslation,
    required this.numberOfAyahs,
    required this.revelationType,
    required this.juzStart,
    required this.juzEnd,
  });

  bool get isMeccan => revelationType == 'Meccan';
}

class JuzMeta {
  final int juzNumber;
  final String arabicName;
  final int startSurahNumber;
  final int startAyahNumber;
  final String startSurahName;
  final int endSurahNumber;
  final int endAyahNumber;
  final String endSurahName;

  const JuzMeta({
    required this.juzNumber,
    required this.arabicName,
    required this.startSurahNumber,
    required this.startAyahNumber,
    required this.startSurahName,
    required this.endSurahNumber,
    required this.endAyahNumber,
    required this.endSurahName,
  });
}

class Ayah {
  final int number;
  final int numberInSurah;
  final int juz;
  final String textArabic;
  final String translationUr;
  final String translationEn;
  final bool sajda;

  const Ayah({
    required this.number,
    required this.numberInSurah,
    required this.juz,
    required this.textArabic,
    required this.translationUr,
    required this.translationEn,
    this.sajda = false,
  });

  Map<String, dynamic> toJson() => {
        'number': number,
        'numberInSurah': numberInSurah,
        'juz': juz,
        'textArabic': textArabic,
        'translationUr': translationUr,
        'translationEn': translationEn,
        'sajda': sajda,
      };

  factory Ayah.fromJson(Map<String, dynamic> json) => Ayah(
        number: (json['number'] as num?)?.toInt() ?? 1,
        numberInSurah: (json['numberInSurah'] as num?)?.toInt() ?? 1,
        juz: (json['juz'] as num?)?.toInt() ?? 1,
        textArabic: json['textArabic'] as String? ?? '',
        translationUr: json['translationUr'] as String? ?? '',
        translationEn: json['translationEn'] as String? ?? '',
        sajda: json['sajda'] as bool? ?? false,
      );
}

class Reciter {
  final String id;
  final String name;
  final String arabicName;
  final String style;
  final String everyAyahFolder;
  final String islamicNetworkCode;

  const Reciter({
    required this.id,
    required this.name,
    required this.arabicName,
    required this.style,
    required this.everyAyahFolder,
    required this.islamicNetworkCode,
  });

  String ayahUrl(int surah, int ayah) {
    final s = surah.toString().padLeft(3, '0');
    final a = ayah.toString().padLeft(3, '0');
    return 'https://everyayah.com/data/$everyAyahFolder/$s$a.mp3';
  }
}

class AdhanVoice {
  final String id;
  final String nameUr;
  final String nameEn;
  final String url;

  const AdhanVoice({
    required this.id,
    required this.nameUr,
    required this.nameEn,
    required this.url,
  });
}

class SiparaMarker {
  final String id;
  final int juzNumber; // 1..30
  final int surahNumber; // 1..114
  final String surahName;
  final int ayahNumber; // 1..maxInSurah
  final int? mushafPage; // optional 1..604
  final String mode; // 'juz' | 'surah' | 'mushaf'
  final String label;
  final String color; // gold | emerald | rose | sky
  final int createdAt;
  final int updatedAt;

  const SiparaMarker({
    required this.id,
    required this.juzNumber,
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    this.mushafPage,
    this.mode = 'surah',
    required this.label,
    required this.color,
    int? createdAt,
    required this.updatedAt,
  }) : createdAt = createdAt ?? updatedAt;

  SiparaMarker copyWith({
    String? id,
    int? juzNumber,
    int? surahNumber,
    String? surahName,
    int? ayahNumber,
    int? mushafPage,
    String? mode,
    String? label,
    String? color,
    int? createdAt,
    int? updatedAt,
  }) =>
      SiparaMarker(
        id: id ?? this.id,
        juzNumber: juzNumber ?? this.juzNumber,
        surahNumber: surahNumber ?? this.surahNumber,
        surahName: surahName ?? this.surahName,
        ayahNumber: ayahNumber ?? this.ayahNumber,
        mushafPage: mushafPage ?? this.mushafPage,
        mode: mode ?? this.mode,
        label: label ?? this.label,
        color: color ?? this.color,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'juzNumber': juzNumber,
        'surahNumber': surahNumber,
        'surahName': surahName,
        'ayahNumber': ayahNumber,
        if (mushafPage != null) 'mushafPage': mushafPage,
        'mode': mode,
        'label': label,
        'color': color,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory SiparaMarker.fromJson(Map<String, dynamic> json) {
    final updated = (json['updatedAt'] as num?)?.toInt() ?? 0;
    final created = (json['createdAt'] as num?)?.toInt() ?? updated;
    final rawMode = (json['mode'] as String?) ?? 'surah';
    final safeMode =
        (rawMode == 'juz' || rawMode == 'surah' || rawMode == 'mushaf')
            ? rawMode
            : 'surah';
    return SiparaMarker(
      id: json['id'] as String? ?? '',
      juzNumber: (json['juzNumber'] as num?)?.toInt() ?? 1,
      surahNumber: (json['surahNumber'] as num?)?.toInt() ?? 1,
      surahName: json['surahName'] as String? ?? '',
      ayahNumber: (json['ayahNumber'] as num?)?.toInt() ?? 1,
      mushafPage: (json['mushafPage'] as num?)?.toInt(),
      mode: safeMode,
      label: json['label'] as String? ?? 'روزانہ تلاوت',
      color: json['color'] as String? ?? 'gold',
      createdAt: created,
      updatedAt: updated,
    );
  }
}

/// Canonical deep-link navigation target passed to QuranReaderScreen.
/// Guarantees exact (surahNumber, ayahNumber) resolution with validated bounds.
class QuranNavigationTarget {
  final int surahNumber; // 1..114
  final int ayahNumber; // 1..maxInSurah
  final int juzNumber; // 1..30
  final int? mushafPage; // optional 1..604
  final String mode; // 'juz' | 'surah' | 'mushaf'
  final String? bookmarkId;
  final bool highlightTarget;
  final bool wasRepaired;
  final int nonce;

  const QuranNavigationTarget({
    required this.surahNumber,
    required this.ayahNumber,
    required this.juzNumber,
    this.mushafPage,
    this.mode = 'surah',
    this.bookmarkId,
    this.highlightTarget = false,
    this.wasRepaired = false,
    this.nonce = 0,
  });

  QuranNavigationTarget copyWith({
    int? surahNumber,
    int? ayahNumber,
    int? juzNumber,
    int? mushafPage,
    String? mode,
    String? bookmarkId,
    bool? highlightTarget,
    bool? wasRepaired,
    int? nonce,
  }) =>
      QuranNavigationTarget(
        surahNumber: surahNumber ?? this.surahNumber,
        ayahNumber: ayahNumber ?? this.ayahNumber,
        juzNumber: juzNumber ?? this.juzNumber,
        mushafPage: mushafPage ?? this.mushafPage,
        mode: mode ?? this.mode,
        bookmarkId: bookmarkId ?? this.bookmarkId,
        highlightTarget: highlightTarget ?? this.highlightTarget,
        wasRepaired: wasRepaired ?? this.wasRepaired,
        nonce: nonce ?? this.nonce,
      );
}

class FavoriteAyah {
  final int surahNumber;
  final int ayahNumber;
  final String surahName;
  final String snippet;

  const FavoriteAyah({
    required this.surahNumber,
    required this.ayahNumber,
    required this.surahName,
    required this.snippet,
  });

  String get key => '$surahNumber:$ayahNumber';

  Map<String, dynamic> toJson() => {
        'surahNumber': surahNumber,
        'ayahNumber': ayahNumber,
        'surahName': surahName,
        'snippet': snippet,
      };

  factory FavoriteAyah.fromJson(Map<String, dynamic> json) => FavoriteAyah(
        surahNumber: (json['surahNumber'] as num?)?.toInt() ?? 1,
        ayahNumber: (json['ayahNumber'] as num?)?.toInt() ?? 1,
        surahName: json['surahName'] as String? ?? '',
        snippet: json['snippet'] as String? ?? '',
      );
}

class LastReadPosition {
  final int surahNumber;
  final int ayahNumber;
  final String surahName;
  final int juzNumber;

  const LastReadPosition({
    required this.surahNumber,
    required this.ayahNumber,
    required this.surahName,
    required this.juzNumber,
  });

  Map<String, dynamic> toJson() => {
        'surahNumber': surahNumber,
        'ayahNumber': ayahNumber,
        'surahName': surahName,
        'juzNumber': juzNumber,
      };

  factory LastReadPosition.fromJson(Map<String, dynamic> json) =>
      LastReadPosition(
        surahNumber: (json['surahNumber'] as num?)?.toInt() ?? 1,
        ayahNumber: (json['ayahNumber'] as num?)?.toInt() ?? 1,
        surahName: json['surahName'] as String? ?? 'الفاتحة',
        juzNumber: (json['juzNumber'] as num?)?.toInt() ?? 1,
      );
}

class AppSettings {
  final AppThemeMode themeMode;
  final int accentColorValue; // User-selectable theme color (default Royal Emerald 0xFF0B6E4F)
  final String language; // 'ur' | 'en' | 'ar'
  final double arabicFontSize;
  final double translationFontSize;
  final String translationMode; // 'ur' | 'en' | 'none'
  final String arabicFontFamily; // 'amiri' | 'scheherazade' | 'naskh' | 'lateef' | 'amiriQuran'
  final bool tajweedColors;
  final bool keepScreenAwake;
  final String reciterId;
  final bool notificationsEnabled;
  final String adhanLength; // 'full' | 'half'
  final String adhanVoiceId; // voice id or 'silent'
  final Map<String, bool> prayerAlarms;
  final bool reminder30Min;
  final bool dailyAyatNotif;
  final bool dailyHadithNotif;
  final String asrMethod; // 'Hanafi' | 'Standard'
  final String cityName;
  final double latitude;
  final double longitude;

  const AppSettings({
    this.themeMode = AppThemeMode.light,
    this.accentColorValue = 0xFF0B6E4F,
    this.language = 'ur',
    this.arabicFontSize = 26,
    this.translationFontSize = 15,
    this.translationMode = 'ur',
    this.arabicFontFamily = 'amiri',
    this.tajweedColors = true,
    this.keepScreenAwake = true,
    this.reciterId = 'mishary_alafasy',
    this.notificationsEnabled = true,
    this.adhanLength = 'full',
    this.adhanVoiceId = 'makkah',
    this.prayerAlarms = const {
      'Fajr': true,
      'Dhuhr': true,
      'Asr': true,
      'Maghrib': true,
      'Isha': true,
    },
    this.reminder30Min = true,
    this.dailyAyatNotif = true,
    this.dailyHadithNotif = true,
    this.asrMethod = 'Hanafi',
    this.cityName = 'Lahore, Pakistan',
    this.latitude = 31.5204,
    this.longitude = 74.3587,
  });

  bool get isRtl => language == 'ur' || language == 'ar';

  AppSettings copyWith({
    AppThemeMode? themeMode,
    int? accentColorValue,
    String? language,
    double? arabicFontSize,
    double? translationFontSize,
    String? translationMode,
    String? arabicFontFamily,
    bool? tajweedColors,
    bool? keepScreenAwake,
    String? reciterId,
    bool? notificationsEnabled,
    String? adhanLength,
    String? adhanVoiceId,
    Map<String, bool>? prayerAlarms,
    bool? reminder30Min,
    bool? dailyAyatNotif,
    bool? dailyHadithNotif,
    String? asrMethod,
    String? cityName,
    double? latitude,
    double? longitude,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      language: language ?? this.language,
      arabicFontSize: arabicFontSize ?? this.arabicFontSize,
      translationFontSize: translationFontSize ?? this.translationFontSize,
      translationMode: translationMode ?? this.translationMode,
      arabicFontFamily: arabicFontFamily ?? this.arabicFontFamily,
      tajweedColors: tajweedColors ?? this.tajweedColors,
      keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
      reciterId: reciterId ?? this.reciterId,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      adhanLength: adhanLength ?? this.adhanLength,
      adhanVoiceId: adhanVoiceId ?? this.adhanVoiceId,
      prayerAlarms: prayerAlarms ?? this.prayerAlarms,
      reminder30Min: reminder30Min ?? this.reminder30Min,
      dailyAyatNotif: dailyAyatNotif ?? this.dailyAyatNotif,
      dailyHadithNotif: dailyHadithNotif ?? this.dailyHadithNotif,
      asrMethod: asrMethod ?? this.asrMethod,
      cityName: cityName ?? this.cityName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'accentColorValue': accentColorValue,
        'language': language,
        'arabicFontSize': arabicFontSize,
        'translationFontSize': translationFontSize,
        'translationMode': translationMode,
        'arabicFontFamily': arabicFontFamily,
        'tajweedColors': tajweedColors,
        'keepScreenAwake': keepScreenAwake,
        'reciterId': reciterId,
        'notificationsEnabled': notificationsEnabled,
        'adhanLength': adhanLength,
        'adhanVoiceId': adhanVoiceId,
        'prayerAlarms': prayerAlarms,
        'reminder30Min': reminder30Min,
        'dailyAyatNotif': dailyAyatNotif,
        'dailyHadithNotif': dailyHadithNotif,
        'asrMethod': asrMethod,
        'cityName': cityName,
        'latitude': latitude,
        'longitude': longitude,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final rawAlarms = json['prayerAlarms'];
    final Map<String, bool> parsedAlarms = {
      'Fajr': true,
      'Dhuhr': true,
      'Asr': true,
      'Maghrib': true,
      'Isha': true,
    };
    if (rawAlarms is Map) {
      rawAlarms.forEach((k, v) {
        parsedAlarms[k.toString()] = v == true;
      });
    }
    return AppSettings(
      themeMode: AppThemeMode.values.firstWhere(
        (m) => m.name == json['themeMode'],
        orElse: () => AppThemeMode.light,
      ),
      accentColorValue: (json['accentColorValue'] as num?)?.toInt() ?? 0xFF0B6E4F,
      language: json['language'] as String? ?? 'ur',
      arabicFontSize: (json['arabicFontSize'] as num?)?.toDouble() ?? 26,
      translationFontSize: (json['translationFontSize'] as num?)?.toDouble() ?? 15,
      translationMode: json['translationMode'] as String? ?? 'ur',
      arabicFontFamily: json['arabicFontFamily'] as String? ?? 'amiri',
      tajweedColors: json['tajweedColors'] as bool? ?? true,
      keepScreenAwake: json['keepScreenAwake'] as bool? ?? true,
      reciterId: json['reciterId'] as String? ?? 'mishary_alafasy',
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      adhanLength: json['adhanLength'] as String? ?? 'full',
      adhanVoiceId: json['adhanVoiceId'] as String? ?? 'makkah',
      prayerAlarms: parsedAlarms,
      reminder30Min: json['reminder30Min'] as bool? ?? true,
      dailyAyatNotif: json['dailyAyatNotif'] as bool? ?? true,
      dailyHadithNotif: json['dailyHadithNotif'] as bool? ?? true,
      asrMethod: json['asrMethod'] as String? ?? 'Hanafi',
      cityName: json['cityName'] as String? ?? 'Lahore, Pakistan',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 31.5204,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 74.3587,
    );
  }
}

class PrayerTimeItem {
  final String key;
  final String nameUr;
  final String nameAr;
  final DateTime time;
  final bool isFard;

  const PrayerTimeItem({
    required this.key,
    required this.nameUr,
    required this.nameAr,
    required this.time,
    this.isFard = true,
  });
}
