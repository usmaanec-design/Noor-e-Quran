import '../models/quran_models.dart';

const List<Reciter> kReciters = [
  Reciter(
    id: 'mishary_alafasy',
    name: 'Mishary Rashid Alafasy',
    arabicName: 'مشاري راشد العفاسي',
    style: 'Murattal',
    everyAyahFolder: 'Alafasy_128kbps',
    islamicNetworkCode: 'ar.alafasy',
  ),
  Reciter(
    id: 'abdul_basit',
    name: 'Abdul Basit Abdus Samad',
    arabicName: 'عبد الباسط عبد الصمد',
    style: 'Murattal',
    everyAyahFolder: 'Abdul_Basit_Murattal_192kbps',
    islamicNetworkCode: 'ar.abdulbasitmurattal',
  ),
  Reciter(
    id: 'abdurrahman_sudais',
    name: 'Abdur-Rahman As-Sudais',
    arabicName: 'عبد الرحمن السديس',
    style: 'Murattal',
    everyAyahFolder: 'Abdurrahmaan_As-Sudais_192kbps',
    islamicNetworkCode: 'ar.abdurrahmaansudais',
  ),
  Reciter(
    id: 'saud_shuraim',
    name: 'Saud Ash-Shuraim',
    arabicName: 'سعود الشريم',
    style: 'Murattal',
    everyAyahFolder: 'Saood_ash-Shuraym_128kbps',
    islamicNetworkCode: 'ar.saoodshuraym',
  ),
  Reciter(
    id: 'mahmoud_husary',
    name: 'Mahmoud Khalil Al-Husary',
    arabicName: 'محمود خليل الحصري',
    style: 'Murattal',
    everyAyahFolder: 'Husary_128kbps',
    islamicNetworkCode: 'ar.husary',
  ),
  Reciter(
    id: 'minshawi',
    name: 'Mohamed Siddiq Al-Minshawi',
    arabicName: 'محمد صديق المنشاوي',
    style: 'Murattal',
    everyAyahFolder: 'Minshawy_Murattal_128kbps',
    islamicNetworkCode: 'ar.minshawi',
  ),
];

const List<AdhanVoice> kAdhanVoices = [
  AdhanVoice(
    id: 'makkah',
    nameUr: 'مسجد الحرام مکہ مکرمہ (شیخ علی ملا)',
    nameEn: 'Makkah (Sheikh Ali Mulla)',
    url: 'https://raw.githubusercontent.com/abodehq/Athan-MP3/master/Sounds/Athan%20Makkah.mp3',
  ),
  AdhanVoice(
    id: 'madinah',
    nameUr: 'مسجد نبوی مدینہ منورہ',
    nameEn: 'Madinah (Masjid An-Nabawi)',
    url: 'https://raw.githubusercontent.com/abodehq/Athan-MP3/master/Sounds/Athan%20Madinah.mp3',
  ),
  AdhanVoice(
    id: 'mishary',
    nameUr: 'شیخ مشاری راشد العفاسی',
    nameEn: 'Mishary Rashid Alafasy',
    url: 'https://raw.githubusercontent.com/abodehq/Athan-MP3/master/Sounds/Athan%20Mishary%20Alafasi.mp3',
  ),
  AdhanVoice(
    id: 'abdulbasit',
    nameUr: 'شیخ عبد الباسط عبد الصمد',
    nameEn: 'Abdul Basit Abdus Samad',
    url: 'https://raw.githubusercontent.com/abodehq/Athan-MP3/master/Sounds/Athan%20Abed%20Albase6.mp3',
  ),
  AdhanVoice(
    id: 'qatami',
    nameUr: 'شیخ ناصر القطامی',
    nameEn: 'Nasser Al-Qatami',
    url: 'https://raw.githubusercontent.com/abodehq/Athan-MP3/master/Sounds/Athan%20Nasser%20Alqatami.mp3',
  ),
  AdhanVoice(
    id: 'fajr_special',
    nameUr: 'فجر خصوصی اذان',
    nameEn: 'Fajr Special Adhan',
    url: 'https://raw.githubusercontent.com/abodehq/Athan-MP3/master/Sounds/Athan%20Al-fajer%20-%20Malek%20chebae.mp3',
  ),
];

const List<JuzMeta> kJuzList = [
  JuzMeta(juzNumber: 1, arabicName: 'الم', startSurahNumber: 1, startAyahNumber: 1, startSurahName: 'الفاتحة', endSurahNumber: 2, endAyahNumber: 141, endSurahName: 'البقرة'),
  JuzMeta(juzNumber: 2, arabicName: 'سَيَقُولُ', startSurahNumber: 2, startAyahNumber: 142, startSurahName: 'البقرة', endSurahNumber: 2, endAyahNumber: 252, endSurahName: 'البقرة'),
  JuzMeta(juzNumber: 3, arabicName: 'تِلْكَ الرُّسُلُ', startSurahNumber: 2, startAyahNumber: 253, startSurahName: 'البقرة', endSurahNumber: 3, endAyahNumber: 92, endSurahName: 'آل عمران'),
  JuzMeta(juzNumber: 4, arabicName: 'لَنْ تَنَالُوا', startSurahNumber: 3, startAyahNumber: 93, startSurahName: 'آل عمران', endSurahNumber: 4, endAyahNumber: 23, endSurahName: 'النساء'),
  JuzMeta(juzNumber: 5, arabicName: 'وَالْمُحْصَنَاتُ', startSurahNumber: 4, startAyahNumber: 24, startSurahName: 'النساء', endSurahNumber: 4, endAyahNumber: 147, endSurahName: 'النساء'),
  JuzMeta(juzNumber: 6, arabicName: 'لَا يُحِبُّ اللَّهُ', startSurahNumber: 4, startAyahNumber: 148, startSurahName: 'النساء', endSurahNumber: 5, endAyahNumber: 81, endSurahName: 'المائدة'),
  JuzMeta(juzNumber: 7, arabicName: 'وَإِذَا سَمِعُوا', startSurahNumber: 5, startAyahNumber: 82, startSurahName: 'المائدة', endSurahNumber: 6, endAyahNumber: 110, endSurahName: 'الأنعام'),
  JuzMeta(juzNumber: 8, arabicName: 'وَلَوْ أَنَّنَا', startSurahNumber: 6, startAyahNumber: 111, startSurahName: 'الأنعام', endSurahNumber: 7, endAyahNumber: 87, endSurahName: 'الأعراف'),
  JuzMeta(juzNumber: 9, arabicName: 'قَالَ الْمَلَأُ', startSurahNumber: 7, startAyahNumber: 88, startSurahName: 'الأعراف', endSurahNumber: 8, endAyahNumber: 40, endSurahName: 'الأنفال'),
  JuzMeta(juzNumber: 10, arabicName: 'وَاعْلَمُوا', startSurahNumber: 8, startAyahNumber: 41, startSurahName: 'الأنفال', endSurahNumber: 9, endAyahNumber: 92, endSurahName: 'التوبة'),
  JuzMeta(juzNumber: 11, arabicName: 'يَعْتَذِرُونَ', startSurahNumber: 9, startAyahNumber: 93, startSurahName: 'التوبة', endSurahNumber: 11, endAyahNumber: 5, endSurahName: 'هود'),
  JuzMeta(juzNumber: 12, arabicName: 'وَمَا مِنْ دَابَّةٍ', startSurahNumber: 11, startAyahNumber: 6, startSurahName: 'هود', endSurahNumber: 12, endAyahNumber: 52, endSurahName: 'يوسف'),
  JuzMeta(juzNumber: 13, arabicName: 'وَمَا أُبَرِّئُ', startSurahNumber: 12, startAyahNumber: 53, startSurahName: 'يوسف', endSurahNumber: 14, endAyahNumber: 52, endSurahName: 'إبراهيم'),
  JuzMeta(juzNumber: 14, arabicName: 'رُبَمَا', startSurahNumber: 15, startAyahNumber: 1, startSurahName: 'الحجر', endSurahNumber: 16, endAyahNumber: 128, endSurahName: 'النحل'),
  JuzMeta(juzNumber: 15, arabicName: 'سُبْحَانَ الَّذِي', startSurahNumber: 17, startAyahNumber: 1, startSurahName: 'الإسراء', endSurahNumber: 18, endAyahNumber: 74, endSurahName: 'الكهف'),
  JuzMeta(juzNumber: 16, arabicName: 'قَالَ أَلَمْ', startSurahNumber: 18, startAyahNumber: 75, startSurahName: 'الكهف', endSurahNumber: 20, endAyahNumber: 135, endSurahName: 'طه'),
  JuzMeta(juzNumber: 17, arabicName: 'اقْتَرَبَ لِلنَّاسِ', startSurahNumber: 21, startAyahNumber: 1, startSurahName: 'الأنبياء', endSurahNumber: 22, endAyahNumber: 78, endSurahName: 'الحج'),
  JuzMeta(juzNumber: 18, arabicName: 'قَدْ أَفْلَحَ', startSurahNumber: 23, startAyahNumber: 1, startSurahName: 'المؤمنون', endSurahNumber: 25, endAyahNumber: 20, endSurahName: 'الفرقان'),
  JuzMeta(juzNumber: 19, arabicName: 'وَقَالَ الَّذِينَ', startSurahNumber: 25, startAyahNumber: 21, startSurahName: 'الفرقان', endSurahNumber: 27, endAyahNumber: 55, endSurahName: 'النمل'),
  JuzMeta(juzNumber: 20, arabicName: 'أَمَّنْ خَلَقَ', startSurahNumber: 27, startAyahNumber: 56, startSurahName: 'النمل', endSurahNumber: 29, endAyahNumber: 45, endSurahName: 'العنكبوت'),
  JuzMeta(juzNumber: 21, arabicName: 'اتْلُ مَا أُوحِيَ', startSurahNumber: 29, startAyahNumber: 46, startSurahName: 'العنكبوت', endSurahNumber: 33, endAyahNumber: 30, endSurahName: 'الأحزاب'),
  JuzMeta(juzNumber: 22, arabicName: 'وَمَنْ يَقْنُتْ', startSurahNumber: 33, startAyahNumber: 31, startSurahName: 'الأحزاب', endSurahNumber: 36, endAyahNumber: 27, endSurahName: 'يس'),
  JuzMeta(juzNumber: 23, arabicName: 'وَمَا لِيَ', startSurahNumber: 36, startAyahNumber: 28, startSurahName: 'يس', endSurahNumber: 39, endAyahNumber: 31, endSurahName: 'الزمر'),
  JuzMeta(juzNumber: 24, arabicName: 'فَمَنْ أَظْلَمُ', startSurahNumber: 39, startAyahNumber: 32, startSurahName: 'الزمر', endSurahNumber: 41, endAyahNumber: 46, endSurahName: 'فصلت'),
  JuzMeta(juzNumber: 25, arabicName: 'إِلَيْهِ يُرَدُّ', startSurahNumber: 41, startAyahNumber: 47, startSurahName: 'فصلت', endSurahNumber: 45, endAyahNumber: 37, endSurahName: 'الجاثية'),
  JuzMeta(juzNumber: 26, arabicName: 'حم', startSurahNumber: 46, startAyahNumber: 1, startSurahName: 'الأحقاف', endSurahNumber: 51, endAyahNumber: 30, endSurahName: 'الذاريات'),
  JuzMeta(juzNumber: 27, arabicName: 'قَالَ فَمَا خَطْبُكُمْ', startSurahNumber: 51, startAyahNumber: 31, startSurahName: 'الذاريات', endSurahNumber: 57, endAyahNumber: 29, endSurahName: 'الحديد'),
  JuzMeta(juzNumber: 28, arabicName: 'قَدْ سَمِعَ اللَّهُ', startSurahNumber: 58, startAyahNumber: 1, startSurahName: 'المجادلة', endSurahNumber: 66, endAyahNumber: 12, endSurahName: 'التحريم'),
  JuzMeta(juzNumber: 29, arabicName: 'تَبَارَكَ الَّذِي', startSurahNumber: 67, startAyahNumber: 1, startSurahName: 'الملك', endSurahNumber: 77, endAyahNumber: 50, endSurahName: 'المرسلات'),
  JuzMeta(juzNumber: 30, arabicName: 'عَمَّ', startSurahNumber: 78, startAyahNumber: 1, startSurahName: 'النبأ', endSurahNumber: 114, endAyahNumber: 6, endSurahName: 'الناس'),
];

const List<SurahMeta> kSurahs = [
  SurahMeta(number: 1, nameAr: 'الفاتحة', englishName: 'Al-Fatihah', englishTranslation: 'The Opener', numberOfAyahs: 7, revelationType: 'Meccan', juzStart: 1, juzEnd: 1),
  SurahMeta(number: 2, nameAr: 'البقرة', englishName: 'Al-Baqarah', englishTranslation: 'The Cow', numberOfAyahs: 286, revelationType: 'Medinan', juzStart: 1, juzEnd: 3),
  SurahMeta(number: 3, nameAr: 'آل عمران', englishName: 'Ali Imran', englishTranslation: 'Family of Imran', numberOfAyahs: 200, revelationType: 'Medinan', juzStart: 3, juzEnd: 4),
  SurahMeta(number: 4, nameAr: 'النساء', englishName: 'An-Nisa', englishTranslation: 'The Women', numberOfAyahs: 176, revelationType: 'Medinan', juzStart: 4, juzEnd: 6),
  SurahMeta(number: 5, nameAr: 'المائدة', englishName: 'Al-Maidah', englishTranslation: 'The Table Spread', numberOfAyahs: 120, revelationType: 'Medinan', juzStart: 6, juzEnd: 7),
  SurahMeta(number: 6, nameAr: 'الأنعام', englishName: 'Al-Anam', englishTranslation: 'The Cattle', numberOfAyahs: 165, revelationType: 'Meccan', juzStart: 7, juzEnd: 8),
  SurahMeta(number: 7, nameAr: 'الأعراف', englishName: 'Al-Araf', englishTranslation: 'The Heights', numberOfAyahs: 206, revelationType: 'Meccan', juzStart: 8, juzEnd: 9),
  SurahMeta(number: 8, nameAr: 'الأنفال', englishName: 'Al-Anfal', englishTranslation: 'The Spoils of War', numberOfAyahs: 75, revelationType: 'Medinan', juzStart: 9, juzEnd: 10),
  SurahMeta(number: 9, nameAr: 'التوبة', englishName: 'At-Tawbah', englishTranslation: 'The Repentance', numberOfAyahs: 129, revelationType: 'Medinan', juzStart: 10, juzEnd: 11),
  SurahMeta(number: 10, nameAr: 'يونس', englishName: 'Yunus', englishTranslation: 'Jonah', numberOfAyahs: 109, revelationType: 'Meccan', juzStart: 11, juzEnd: 11),
  SurahMeta(number: 11, nameAr: 'هود', englishName: 'Hud', englishTranslation: 'Hud', numberOfAyahs: 123, revelationType: 'Meccan', juzStart: 11, juzEnd: 12),
  SurahMeta(number: 12, nameAr: 'يوسف', englishName: 'Yusuf', englishTranslation: 'Joseph', numberOfAyahs: 111, revelationType: 'Meccan', juzStart: 12, juzEnd: 13),
  SurahMeta(number: 13, nameAr: 'الرعد', englishName: 'Ar-Rad', englishTranslation: 'The Thunder', numberOfAyahs: 43, revelationType: 'Medinan', juzStart: 13, juzEnd: 13),
  SurahMeta(number: 14, nameAr: 'إبراهيم', englishName: 'Ibrahim', englishTranslation: 'Abraham', numberOfAyahs: 52, revelationType: 'Meccan', juzStart: 13, juzEnd: 13),
  SurahMeta(number: 15, nameAr: 'الحجر', englishName: 'Al-Hijr', englishTranslation: 'The Rocky Tract', numberOfAyahs: 99, revelationType: 'Meccan', juzStart: 14, juzEnd: 14),
  SurahMeta(number: 16, nameAr: 'النحل', englishName: 'An-Nahl', englishTranslation: 'The Bee', numberOfAyahs: 128, revelationType: 'Meccan', juzStart: 14, juzEnd: 14),
  SurahMeta(number: 17, nameAr: 'الإسراء', englishName: 'Al-Isra', englishTranslation: 'The Night Journey', numberOfAyahs: 111, revelationType: 'Meccan', juzStart: 15, juzEnd: 15),
  SurahMeta(number: 18, nameAr: 'الكهف', englishName: 'Al-Kahf', englishTranslation: 'The Cave', numberOfAyahs: 110, revelationType: 'Meccan', juzStart: 15, juzEnd: 16),
  SurahMeta(number: 19, nameAr: 'مريم', englishName: 'Maryam', englishTranslation: 'Mary', numberOfAyahs: 98, revelationType: 'Meccan', juzStart: 16, juzEnd: 16),
  SurahMeta(number: 20, nameAr: 'طه', englishName: 'Taha', englishTranslation: 'Ta-Ha', numberOfAyahs: 135, revelationType: 'Meccan', juzStart: 16, juzEnd: 16),
  SurahMeta(number: 21, nameAr: 'الأنبياء', englishName: 'Al-Anbiya', englishTranslation: 'The Prophets', numberOfAyahs: 112, revelationType: 'Meccan', juzStart: 17, juzEnd: 17),
  SurahMeta(number: 22, nameAr: 'الحج', englishName: 'Al-Hajj', englishTranslation: 'The Pilgrimage', numberOfAyahs: 78, revelationType: 'Medinan', juzStart: 17, juzEnd: 17),
  SurahMeta(number: 23, nameAr: 'المؤمنون', englishName: 'Al-Muminun', englishTranslation: 'The Believers', numberOfAyahs: 118, revelationType: 'Meccan', juzStart: 18, juzEnd: 18),
  SurahMeta(number: 24, nameAr: 'النور', englishName: 'An-Nur', englishTranslation: 'The Light', numberOfAyahs: 64, revelationType: 'Medinan', juzStart: 18, juzEnd: 18),
  SurahMeta(number: 25, nameAr: 'الفرقان', englishName: 'Al-Furqan', englishTranslation: 'The Criterion', numberOfAyahs: 77, revelationType: 'Meccan', juzStart: 18, juzEnd: 19),
  SurahMeta(number: 26, nameAr: 'الشعراء', englishName: 'Ash-Shuara', englishTranslation: 'The Poets', numberOfAyahs: 227, revelationType: 'Meccan', juzStart: 19, juzEnd: 19),
  SurahMeta(number: 27, nameAr: 'النمل', englishName: 'An-Naml', englishTranslation: 'The Ant', numberOfAyahs: 93, revelationType: 'Meccan', juzStart: 19, juzEnd: 20),
  SurahMeta(number: 28, nameAr: 'القصص', englishName: 'Al-Qasas', englishTranslation: 'The Stories', numberOfAyahs: 88, revelationType: 'Meccan', juzStart: 20, juzEnd: 20),
  SurahMeta(number: 29, nameAr: 'العنكبوت', englishName: 'Al-Ankabut', englishTranslation: 'The Spider', numberOfAyahs: 69, revelationType: 'Meccan', juzStart: 20, juzEnd: 21),
  SurahMeta(number: 30, nameAr: 'الروم', englishName: 'Ar-Rum', englishTranslation: 'The Romans', numberOfAyahs: 60, revelationType: 'Meccan', juzStart: 21, juzEnd: 21),
  SurahMeta(number: 31, nameAr: 'لقمان', englishName: 'Luqman', englishTranslation: 'Luqman', numberOfAyahs: 34, revelationType: 'Meccan', juzStart: 21, juzEnd: 21),
  SurahMeta(number: 32, nameAr: 'السجدة', englishName: 'As-Sajdah', englishTranslation: 'The Prostration', numberOfAyahs: 30, revelationType: 'Meccan', juzStart: 21, juzEnd: 21),
  SurahMeta(number: 33, nameAr: 'الأحزاب', englishName: 'Al-Ahzab', englishTranslation: 'The Combined Forces', numberOfAyahs: 73, revelationType: 'Medinan', juzStart: 21, juzEnd: 22),
  SurahMeta(number: 34, nameAr: 'سبأ', englishName: 'Saba', englishTranslation: 'Sheba', numberOfAyahs: 54, revelationType: 'Meccan', juzStart: 22, juzEnd: 22),
  SurahMeta(number: 35, nameAr: 'فاطر', englishName: 'Fatir', englishTranslation: 'Originator', numberOfAyahs: 45, revelationType: 'Meccan', juzStart: 22, juzEnd: 22),
  SurahMeta(number: 36, nameAr: 'يس', englishName: 'Ya-Sin', englishTranslation: 'Ya Sin', numberOfAyahs: 83, revelationType: 'Meccan', juzStart: 22, juzEnd: 23),
  SurahMeta(number: 37, nameAr: 'الصافات', englishName: 'As-Saffat', englishTranslation: 'Those Ranged in Ranks', numberOfAyahs: 182, revelationType: 'Meccan', juzStart: 23, juzEnd: 23),
  SurahMeta(number: 38, nameAr: 'ص', englishName: 'Sad', englishTranslation: 'Sad', numberOfAyahs: 88, revelationType: 'Meccan', juzStart: 23, juzEnd: 23),
  SurahMeta(number: 39, nameAr: 'الزمر', englishName: 'Az-Zumar', englishTranslation: 'The Troops', numberOfAyahs: 75, revelationType: 'Meccan', juzStart: 23, juzEnd: 24),
  SurahMeta(number: 40, nameAr: 'غافر', englishName: 'Ghafir', englishTranslation: 'The Forgiver', numberOfAyahs: 85, revelationType: 'Meccan', juzStart: 24, juzEnd: 24),
  SurahMeta(number: 41, nameAr: 'فصلت', englishName: 'Fussilat', englishTranslation: 'Explained in Detail', numberOfAyahs: 54, revelationType: 'Meccan', juzStart: 24, juzEnd: 25),
  SurahMeta(number: 42, nameAr: 'الشورى', englishName: 'Ash-Shuraa', englishTranslation: 'The Consultation', numberOfAyahs: 53, revelationType: 'Meccan', juzStart: 25, juzEnd: 25),
  SurahMeta(number: 43, nameAr: 'الزخرف', englishName: 'Az-Zukhruf', englishTranslation: 'Ornaments of Gold', numberOfAyahs: 89, revelationType: 'Meccan', juzStart: 25, juzEnd: 25),
  SurahMeta(number: 44, nameAr: 'الدخان', englishName: 'Ad-Dukhan', englishTranslation: 'The Smoke', numberOfAyahs: 59, revelationType: 'Meccan', juzStart: 25, juzEnd: 25),
  SurahMeta(number: 45, nameAr: 'الجاثية', englishName: 'Al-Jathiyah', englishTranslation: 'The Crouching', numberOfAyahs: 37, revelationType: 'Meccan', juzStart: 25, juzEnd: 25),
  SurahMeta(number: 46, nameAr: 'الأحقاف', englishName: 'Al-Ahqaf', englishTranslation: 'The Wind-Curved Sandhills', numberOfAyahs: 35, revelationType: 'Meccan', juzStart: 26, juzEnd: 26),
  SurahMeta(number: 47, nameAr: 'محمد', englishName: 'Muhammad', englishTranslation: 'Muhammad', numberOfAyahs: 38, revelationType: 'Medinan', juzStart: 26, juzEnd: 26),
  SurahMeta(number: 48, nameAr: 'الفتح', englishName: 'Al-Fath', englishTranslation: 'The Victory', numberOfAyahs: 29, revelationType: 'Medinan', juzStart: 26, juzEnd: 26),
  SurahMeta(number: 49, nameAr: 'الحجرات', englishName: 'Al-Hujurat', englishTranslation: 'The Rooms', numberOfAyahs: 18, revelationType: 'Medinan', juzStart: 26, juzEnd: 26),
  SurahMeta(number: 50, nameAr: 'ق', englishName: 'Qaf', englishTranslation: 'Qaf', numberOfAyahs: 45, revelationType: 'Meccan', juzStart: 26, juzEnd: 26),
  SurahMeta(number: 51, nameAr: 'الذاريات', englishName: 'Adh-Dhariyat', englishTranslation: 'The Winnowing Winds', numberOfAyahs: 60, revelationType: 'Meccan', juzStart: 26, juzEnd: 27),
  SurahMeta(number: 52, nameAr: 'الطور', englishName: 'At-Tur', englishTranslation: 'The Mount', numberOfAyahs: 49, revelationType: 'Meccan', juzStart: 27, juzEnd: 27),
  SurahMeta(number: 53, nameAr: 'النجم', englishName: 'An-Najm', englishTranslation: 'The Star', numberOfAyahs: 62, revelationType: 'Meccan', juzStart: 27, juzEnd: 27),
  SurahMeta(number: 54, nameAr: 'القمر', englishName: 'Al-Qamar', englishTranslation: 'The Moon', numberOfAyahs: 55, revelationType: 'Meccan', juzStart: 27, juzEnd: 27),
  SurahMeta(number: 55, nameAr: 'الرحمن', englishName: 'Ar-Rahman', englishTranslation: 'The Beneficent', numberOfAyahs: 78, revelationType: 'Medinan', juzStart: 27, juzEnd: 27),
  SurahMeta(number: 56, nameAr: 'الواقعة', englishName: 'Al-Waqiah', englishTranslation: 'The Inevitable', numberOfAyahs: 96, revelationType: 'Meccan', juzStart: 27, juzEnd: 27),
  SurahMeta(number: 57, nameAr: 'الحديد', englishName: 'Al-Hadid', englishTranslation: 'The Iron', numberOfAyahs: 29, revelationType: 'Medinan', juzStart: 27, juzEnd: 27),
  SurahMeta(number: 58, nameAr: 'المجادلة', englishName: 'Al-Mujadila', englishTranslation: 'The Pleading Woman', numberOfAyahs: 22, revelationType: 'Medinan', juzStart: 28, juzEnd: 28),
  SurahMeta(number: 59, nameAr: 'الحشر', englishName: 'Al-Hashr', englishTranslation: 'The Exile', numberOfAyahs: 24, revelationType: 'Medinan', juzStart: 28, juzEnd: 28),
  SurahMeta(number: 60, nameAr: 'الممتحنة', englishName: 'Al-Mumtahanah', englishTranslation: 'She That Is Examined', numberOfAyahs: 13, revelationType: 'Medinan', juzStart: 28, juzEnd: 28),
  SurahMeta(number: 61, nameAr: 'الصف', englishName: 'As-Saf', englishTranslation: 'The Ranks', numberOfAyahs: 14, revelationType: 'Medinan', juzStart: 28, juzEnd: 28),
  SurahMeta(number: 62, nameAr: 'الجمعة', englishName: 'Al-Jumuah', englishTranslation: 'Friday', numberOfAyahs: 11, revelationType: 'Medinan', juzStart: 28, juzEnd: 28),
  SurahMeta(number: 63, nameAr: 'المنافقون', englishName: 'Al-Munafiqun', englishTranslation: 'The Hypocrites', numberOfAyahs: 11, revelationType: 'Medinan', juzStart: 28, juzEnd: 28),
  SurahMeta(number: 64, nameAr: 'التغابن', englishName: 'At-Taghabun', englishTranslation: 'Mutual Disillusion', numberOfAyahs: 18, revelationType: 'Medinan', juzStart: 28, juzEnd: 28),
  SurahMeta(number: 65, nameAr: 'الطلاق', englishName: 'At-Talaq', englishTranslation: 'The Divorce', numberOfAyahs: 12, revelationType: 'Medinan', juzStart: 28, juzEnd: 28),
  SurahMeta(number: 66, nameAr: 'التحريم', englishName: 'At-Tahrim', englishTranslation: 'The Prohibition', numberOfAyahs: 12, revelationType: 'Medinan', juzStart: 28, juzEnd: 28),
  SurahMeta(number: 67, nameAr: 'الملك', englishName: 'Al-Mulk', englishTranslation: 'The Sovereignty', numberOfAyahs: 30, revelationType: 'Meccan', juzStart: 29, juzEnd: 29),
  SurahMeta(number: 68, nameAr: 'القلم', englishName: 'Al-Qalam', englishTranslation: 'The Pen', numberOfAyahs: 52, revelationType: 'Meccan', juzStart: 29, juzEnd: 29),
  SurahMeta(number: 69, nameAr: 'الحاقة', englishName: 'Al-Haqqah', englishTranslation: 'The Reality', numberOfAyahs: 52, revelationType: 'Meccan', juzStart: 29, juzEnd: 29),
  SurahMeta(number: 70, nameAr: 'المعارج', englishName: 'Al-Maarij', englishTranslation: 'The Ascending Stairways', numberOfAyahs: 44, revelationType: 'Meccan', juzStart: 29, juzEnd: 29),
  SurahMeta(number: 71, nameAr: 'نوح', englishName: 'Nuh', englishTranslation: 'Noah', numberOfAyahs: 28, revelationType: 'Meccan', juzStart: 29, juzEnd: 29),
  SurahMeta(number: 72, nameAr: 'الجن', englishName: 'Al-Jinn', englishTranslation: 'The Jinn', numberOfAyahs: 28, revelationType: 'Meccan', juzStart: 29, juzEnd: 29),
  SurahMeta(number: 73, nameAr: 'المزمل', englishName: 'Al-Muzzammil', englishTranslation: 'The Enshrouded One', numberOfAyahs: 20, revelationType: 'Meccan', juzStart: 29, juzEnd: 29),
  SurahMeta(number: 74, nameAr: 'المدثر', englishName: 'Al-Muddaththir', englishTranslation: 'The Cloaked One', numberOfAyahs: 56, revelationType: 'Meccan', juzStart: 29, juzEnd: 29),
  SurahMeta(number: 75, nameAr: 'القيامة', englishName: 'Al-Qiyamah', englishTranslation: 'The Resurrection', numberOfAyahs: 40, revelationType: 'Meccan', juzStart: 29, juzEnd: 29),
  SurahMeta(number: 76, nameAr: 'الإنسان', englishName: 'Al-Insan', englishTranslation: 'The Man', numberOfAyahs: 31, revelationType: 'Medinan', juzStart: 29, juzEnd: 29),
  SurahMeta(number: 77, nameAr: 'المرسلات', englishName: 'Al-Mursalat', englishTranslation: 'The Emissaries', numberOfAyahs: 50, revelationType: 'Meccan', juzStart: 29, juzEnd: 29),
  SurahMeta(number: 78, nameAr: 'النبأ', englishName: 'An-Naba', englishTranslation: 'The Tidings', numberOfAyahs: 40, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 79, nameAr: 'النازعات', englishName: 'An-Naziat', englishTranslation: 'Those Who Drag Forth', numberOfAyahs: 46, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 80, nameAr: 'عبس', englishName: 'Abasa', englishTranslation: 'He Frowned', numberOfAyahs: 42, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 81, nameAr: 'التكوير', englishName: 'At-Takwir', englishTranslation: 'The Overthrowing', numberOfAyahs: 29, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 82, nameAr: 'الانفطار', englishName: 'Al-Infitar', englishTranslation: 'The Cleaving', numberOfAyahs: 19, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 83, nameAr: 'المطففين', englishName: 'Al-Mutaffifin', englishTranslation: 'The Defrauding', numberOfAyahs: 36, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 84, nameAr: 'الانشقاق', englishName: 'Al-Inshiqaq', englishTranslation: 'The Sundering', numberOfAyahs: 25, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 85, nameAr: 'البروج', englishName: 'Al-Buruj', englishTranslation: 'The Mansions of the Stars', numberOfAyahs: 22, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 86, nameAr: 'الطارق', englishName: 'At-Tariq', englishTranslation: 'The Nightcommer', numberOfAyahs: 17, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 87, nameAr: 'الأعلى', englishName: 'Al-Ala', englishTranslation: 'The Most High', numberOfAyahs: 19, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 88, nameAr: 'الغاشية', englishName: 'Al-Ghashiyah', englishTranslation: 'The Overwhelming', numberOfAyahs: 26, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 89, nameAr: 'الفجر', englishName: 'Al-Fajr', englishTranslation: 'The Dawn', numberOfAyahs: 30, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 90, nameAr: 'البلد', englishName: 'Al-Balad', englishTranslation: 'The City', numberOfAyahs: 20, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 91, nameAr: 'الشمس', englishName: 'Ash-Shams', englishTranslation: 'The Sun', numberOfAyahs: 15, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 92, nameAr: 'الليل', englishName: 'Al-Layl', englishTranslation: 'The Night', numberOfAyahs: 21, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 93, nameAr: 'الضحى', englishName: 'Ad-Duhaa', englishTranslation: 'The Morning Hours', numberOfAyahs: 11, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 94, nameAr: 'الشرح', englishName: 'Ash-Sharh', englishTranslation: 'The Relief', numberOfAyahs: 8, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 95, nameAr: 'التين', englishName: 'At-Tin', englishTranslation: 'The Fig', numberOfAyahs: 8, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 96, nameAr: 'العلق', englishName: 'Al-Alaq', englishTranslation: 'The Clot', numberOfAyahs: 19, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 97, nameAr: 'القدر', englishName: 'Al-Qadr', englishTranslation: 'The Power', numberOfAyahs: 5, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 98, nameAr: 'البينة', englishName: 'Al-Bayyinah', englishTranslation: 'The Clear Proof', numberOfAyahs: 8, revelationType: 'Medinan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 99, nameAr: 'الزلزلة', englishName: 'Az-Zalzalah', englishTranslation: 'The Earthquake', numberOfAyahs: 8, revelationType: 'Medinan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 100, nameAr: 'العاديات', englishName: 'Al-Adiyat', englishTranslation: 'The Courser', numberOfAyahs: 11, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 101, nameAr: 'القارعة', englishName: 'Al-Qariah', englishTranslation: 'The Calamity', numberOfAyahs: 11, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 102, nameAr: 'التكاثر', englishName: 'At-Takathur', englishTranslation: 'The Rivalry', numberOfAyahs: 8, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 103, nameAr: 'العصر', englishName: 'Al-Asr', englishTranslation: 'The Declining Day', numberOfAyahs: 3, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 104, nameAr: 'الهمزة', englishName: 'Al-Humazah', englishTranslation: 'The Traducer', numberOfAyahs: 9, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 105, nameAr: 'الفيل', englishName: 'Al-Fil', englishTranslation: 'The Elephant', numberOfAyahs: 5, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 106, nameAr: 'قريش', englishName: 'Quraysh', englishTranslation: 'Quraysh', numberOfAyahs: 4, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 107, nameAr: 'الماعون', englishName: 'Al-Maun', englishTranslation: 'The Small Kindnesses', numberOfAyahs: 7, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 108, nameAr: 'الكوثر', englishName: 'Al-Kawthar', englishTranslation: 'The Abundance', numberOfAyahs: 3, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 109, nameAr: 'الكافرون', englishName: 'Al-Kafirun', englishTranslation: 'The Disbelievers', numberOfAyahs: 6, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 110, nameAr: 'النصر', englishName: 'An-Nasr', englishTranslation: 'The Divine Support', numberOfAyahs: 3, revelationType: 'Medinan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 111, nameAr: 'المسد', englishName: 'Al-Masad', englishTranslation: 'The Palm Fiber', numberOfAyahs: 5, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 112, nameAr: 'الإخلاص', englishName: 'Al-Ikhlas', englishTranslation: 'The Sincerity', numberOfAyahs: 4, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 113, nameAr: 'الفلق', englishName: 'Al-Falaq', englishTranslation: 'The Daybreak', numberOfAyahs: 5, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
  SurahMeta(number: 114, nameAr: 'الناس', englishName: 'An-Nas', englishTranslation: 'Mankind', numberOfAyahs: 6, revelationType: 'Meccan', juzStart: 30, juzEnd: 30),
];

SurahMeta getSurahMeta(int surahNumber) {
  return kSurahs.firstWhere(
    (s) => s.number == surahNumber,
    orElse: () => kSurahs.first,
  );
}

List<SurahMeta> getSurahsInJuz(int juzNumber) {
  return kSurahs
      .where((s) => s.juzStart <= juzNumber && s.juzEnd >= juzNumber)
      .toList();
}

Reciter getReciterById(String id) {
  return kReciters.firstWhere(
    (r) => r.id == id,
    orElse: () => kReciters.first,
  );
}

AdhanVoice getAdhanVoiceById(String id) {
  return kAdhanVoices.firstWhere(
    (v) => v.id == id,
    orElse: () => kAdhanVoices.first,
  );
}

class DailyAyahQuote {
  final String arabic;
  final String urdu;
  final String english;
  final String reference;
  final int surahNumber;
  final int ayahNumber;

  const DailyAyahQuote({
    required this.arabic,
    required this.urdu,
    required this.english,
    required this.reference,
    required this.surahNumber,
    required this.ayahNumber,
  });
}

const List<DailyAyahQuote> kDailyAyahs = [
  DailyAyahQuote(
    arabic: 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
    urdu: 'خبردار! اللہ کے ذکر سے ہی دلوں کو اطمینان حاصل ہوتا ہے۔',
    english: 'Verily, in the remembrance of Allah do hearts find rest.',
    reference: 'سورۃ الرعد • 13:28',
    surahNumber: 13,
    ayahNumber: 28,
  ),
  DailyAyahQuote(
    arabic: 'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا',
    urdu: 'پس بے شک مشکل کے ساتھ آسانی ہے۔',
    english: 'For indeed, with hardship comes ease.',
    reference: 'سورۃ الشرح • 94:5',
    surahNumber: 94,
    ayahNumber: 5,
  ),
  DailyAyahQuote(
    arabic: 'وَمَنْ يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ',
    urdu: 'اور جو اللہ پر بھروسہ کرے تو وہ اس کے لیے کافی ہے۔',
    english: 'And whoever relies upon Allah — then He is sufficient for him.',
    reference: 'سورۃ الطلاق • 65:3',
    surahNumber: 65,
    ayahNumber: 3,
  ),
  DailyAyahQuote(
    arabic: 'رَبِّ زِدْنِي عِلْمًا',
    urdu: 'اے میرے رب! میرے علم میں اضافہ فرما۔',
    english: 'My Lord, increase me in knowledge.',
    reference: 'سورۃ طہ • 20:114',
    surahNumber: 20,
    ayahNumber: 114,
  ),
];
