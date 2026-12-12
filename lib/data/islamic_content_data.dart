class HadithEntry {
  final String titleUr;
  final String arabic;
  final String urdu;
  final String source;
  final String grade;

  const HadithEntry({
    required this.titleUr,
    required this.arabic,
    required this.urdu,
    required this.source,
    required this.grade,
  });
}

class DuaEntry {
  final String categoryUr;
  final String titleUr;
  final String arabic;
  final String urdu;
  final String reference;

  const DuaEntry({
    required this.categoryUr,
    required this.titleUr,
    required this.arabic,
    required this.urdu,
    required this.reference,
  });
}

class KalimaEntry {
  final int number;
  final String titleUr;
  final String arabic;
  final String urdu;

  const KalimaEntry({
    required this.number,
    required this.titleUr,
    required this.arabic,
    required this.urdu,
  });
}

class SacredNameEntry {
  final int number;
  final String arabic;
  final String urdu;
  final String meaningUr;

  const SacredNameEntry({
    required this.number,
    required this.arabic,
    required this.urdu,
    required this.meaningUr,
  });
}

class ManzilSection {
  final String titleUr;
  final int surahNumber;
  final int startAyah;
  final String rangeText;

  const ManzilSection(this.titleUr, this.surahNumber, this.startAyah, this.rangeText);
}

class DhikrPreset {
  final String arabic;
  final String urdu;
  final String virtue;
  final int defaultTarget;

  const DhikrPreset(this.arabic, this.urdu, this.virtue, this.defaultTarget);
}

const List<DhikrPreset> kDhikrPresets = [
  DhikrPreset('سُبْحَانَ اللَّهِ', 'اللہ پاک ہے', 'میزانِ عمل کو بھر دیتا ہے', 33),
  DhikrPreset('الْحَمْدُ لِلَّهِ', 'تمام تعریفیں اللہ کے لیے ہیں', 'شکر کی بہترین دعا', 33),
  DhikrPreset('اللَّهُ أَكْبَرُ', 'اللہ سب سے بڑا ہے', 'آسمان و زمین کے درمیان ثواب', 34),
  DhikrPreset('أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ', 'میں اللہ سے معافی مانگتا ہوں', 'گناہوں کی مغفرت اور رزق میں برکت', 100),
  DhikrPreset('اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ', 'درودِ پاک ﷺ', 'ایک درود پر دس رحمتیں نازل ہوتی ہیں', 100),
  DhikrPreset('لَا إِلٰهَ إِلَّا اللَّهُ', 'اللہ کے سوا کوئی معبود نہیں', 'سب سے افضل ذکر', 100),
];

const List<HadithEntry> kHadithList = [
  HadithEntry(
    titleUr: 'اعمال کا دارومدار نیتوں پر ہے',
    arabic: 'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى',
    urdu: 'بے شک تمام اعمال کا دارومدار نیتوں پر ہے اور ہر شخص کو وہی ملے گا جس کی اس نے نیت کی۔',
    source: 'صحیح البخاری • 1',
    grade: 'صحیح',
  ),
  HadithEntry(
    titleUr: 'بہترین شخص وہ ہے جو قرآن سیکھے اور سکھائے',
    arabic: 'خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ',
    urdu: 'تم میں سب سے بہتر وہ شخص ہے جو قرآن سیکھے اور دوسروں کو سکھائے۔',
    source: 'صحیح البخاری • 5027',
    grade: 'صحیح',
  ),
  HadithEntry(
    titleUr: 'نماز مومن کا نور ہے',
    arabic: 'الطُّهُورُ شَطْرُ الإِيمَانِ، وَالْحَمْدُ لِلَّهِ تَمْلَأُ الْمِيزَانَ، وَالصَّلَاةُ نُورٌ',
    urdu: 'پاکیزگی نصف ایمان ہے، الحمد للہ میزان کو بھر دیتا ہے، اور نماز نور ہے۔',
    source: 'صحیح مسلم • 223',
    grade: 'صحیح',
  ),
  HadithEntry(
    titleUr: 'مسلمان کے حسنِ اخلاق کی فضیلت',
    arabic: 'إِنَّ مِنْ أَحَبِّكُمْ إِلَيَّ وَأَقْرَبِكُمْ مِنِّي مَجْلِسًا يَوْمَ الْقِيَامَةِ أَحَاسِنَكُمْ أَخْلَاقًا',
    urdu: 'قیامت کے دن تم میں میرے سب سے زیادہ محبوب اور مجھ سے قریب وہ لوگ ہوں گے جن کے اخلاق سب سے اچھے ہوں گے۔',
    source: 'جامع الترمذی • 2018',
    grade: 'صحیح',
  ),
  HadithEntry(
    titleUr: 'علم کی تلاش جنت کا راستہ ہے',
    arabic: 'مَنْ سَلَكَ طَرِيقًا يَلْتَمِسُ فِيهِ عِلْمًا سَهَّلَ اللَّهُ لَهُ بِهِ طَرِيقًا إِلَى الْجَنَّةِ',
    urdu: 'جو شخص علم حاصل کرنے کے لیے کسی راستے پر چلتا ہے، اللہ تعالیٰ اس کے لیے جنت کا راستہ آسان فرما دیتا ہے۔',
    source: 'صحیح مسلم • 2699',
    grade: 'صحیح',
  ),
  HadithEntry(
    titleUr: 'آسانی پیدا کرو، تنگی نہ کرو',
    arabic: 'يَسِّرُوا وَلَا تُعَسِّرُوا، وَبَشِّرُوا وَلَا تُنَفِّرُوا',
    urdu: 'لوگوں کے لیے آسانی پیدا کرو اور مشکل نہ ڈالو، خوشخبری سناؤ اور نفرت نہ پھیلاؤ۔',
    source: 'صحیح البخاری • 69',
    grade: 'صحیح',
  ),
];

const List<DuaEntry> kMasnoonDuas = [
  DuaEntry(
    categoryUr: 'صبح و شام',
    titleUr: 'صبح و شام حفاظت کی دعا',
    arabic: 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
    urdu: 'اللہ کے نام سے جس کے نام کی برکت سے زمین و آسمان کی کوئی چیز نقصان نہیں پہنچا سکتی اور وہ سننے والا، جاننے والا ہے۔ (3 مرتبہ)',
    reference: 'سنن ابی داؤد • 5088',
  ),
  DuaEntry(
    categoryUr: 'سونے و بیداری',
    titleUr: 'سونے سے پہلے کی دعا',
    arabic: 'اللَّهُمَّ بِاسْمِكَ أَمُوتُ وَأَحْيَا',
    urdu: 'اے اللہ! تیرے ہی نام کے ساتھ میں سوتا (مرتا) ہوں اور جاگتا (جیتا) ہوں۔',
    reference: 'صحیح البخاری • 6324',
  ),
  DuaEntry(
    categoryUr: 'والدین',
    titleUr: 'والدین کے لیے قرآنی دعا',
    arabic: 'رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا',
    urdu: 'اے میرے رب! ان دونوں (والدین) پر رحم فرما جیسا کہ انہوں نے بچپن میں میری پرورش کی۔',
    reference: 'سورۃ الإسراء • 17:24',
  ),
  DuaEntry(
    categoryUr: 'شفا و عافیت',
    titleUr: 'بیماری سے شفا کی دعا',
    arabic: 'اللَّهُمَّ رَبَّ النَّاسِ أَذْهِبِ الْبَاسَ، اشْفِهِ وَأَنْتَ الشَّافِي لَا شِفَاءَ إِلَّا شِفَاؤُكَ',
    urdu: 'اے اللہ! لوگوں کے رب، تکلیف دور فرما دے اور شفا عطا فرما، تو ہی شفا دینے والا ہے۔',
    reference: 'صحیح البخاری • 5675',
  ),
  DuaEntry(
    categoryUr: 'سفر',
    titleUr: 'سفر پر روانہ ہونے کی دعا',
    arabic: 'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هٰذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَىٰ رَبِّنَا لَمُنْقَلِبُونَ',
    urdu: 'پاک ہے وہ ذات جس نے اس سواری کو ہمارے تابع کر دیا، حالانکہ ہم اسے قابو میں لانے والے نہ تھے، اور بے شک ہمیں اپنے رب کی طرف لوٹ کر جانا ہے۔',
    reference: 'صحیح مسلم • 1342',
  ),
  DuaEntry(
    categoryUr: 'رزق و برکت',
    titleUr: 'حلال رزق اور قرض سے نجات کی دعا',
    arabic: 'اللَّهُمَّ اكْفِنِي بِحَلَالِكَ عَنْ حَرَامِكَ وَأَغْنِنِي بِفَضْلِكَ عَمَّنْ سِوَاكَ',
    urdu: 'اے اللہ! مجھے اپنے حلال کے ذریعے اپنے حرام سے بے نیاز کر دے اور اپنے فضل سے اپنے سوا سب سے غنی فرما دے۔',
    reference: 'جامع الترمذی • 3563',
  ),
];

const List<KalimaEntry> kSixKalimas = [
  KalimaEntry(
    number: 1,
    titleUr: 'پہلا کلمہ طیب',
    arabic: 'لَا إِلٰهَ إِلَّا اللَّهُ مُحَمَّدٌ رَسُولُ اللَّهِ',
    urdu: 'اللہ کے سوا کوئی معبود نہیں، حضرت محمد ﷺ اللہ کے رسول ہیں۔',
  ),
  KalimaEntry(
    number: 2,
    titleUr: 'دوسرا کلمہ شہادت',
    arabic: 'أَشْهَدُ أَنْ لَا إِلٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ',
    urdu: 'میں گواہی دیتا ہوں کہ اللہ کے سوا کوئی معبود نہیں وہ اکیلا ہے اس کا کوئی شریک نہیں، اور میں گواہی دیتا ہوں کہ حضرت محمد ﷺ اس کے بندے اور رسول ہیں۔',
  ),
  KalimaEntry(
    number: 3,
    titleUr: 'تیسرا کلمہ تمجید',
    arabic: 'سُبْحَانَ اللَّهِ وَالْحَمْدُ لِلَّهِ وَلَا إِلٰهَ إِلَّا اللَّهُ وَاللَّهُ أَكْبَرُ وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ الْعَلِيِّ الْعَظِيمِ',
    urdu: 'اللہ پاک ہے اور تمام تعریفیں اللہ ہی کے لیے ہیں اور اللہ کے سوا کوئی معبود نہیں اور اللہ سب سے بڑا ہے، گناہوں سے بچنے اور نیکی کرنے کی طاقت صرف اللہ ہی کی طرف سے ہے جو بلند اور عظمت والا ہے۔',
  ),
  KalimaEntry(
    number: 4,
    titleUr: 'چوتھا کلمہ توحید',
    arabic: 'لَا إِلٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ يُحْيِي وَيُمِيتُ وَهُوَ حَيٌّ لَا يَمُوتُ أَبَدًا أَبَدًا، ذُو الْجَلَالِ وَالْإِكْرَامِ، بِيَدِهِ الْخَيْرُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ',
    urdu: 'اللہ کے سوا کوئی معبود نہیں وہ اکیلا ہے اس کا کوئی شریک نہیں، اسی کے لیے بادشاہی اور تمام تعریفیں ہیں، وہی زندہ کرتا اور مارتا ہے، اور وہ ہمیشہ زندہ رہنے والا ہے، جلال اور بزرگی والا ہے، اسی کے ہاتھ میں بھلائی ہے اور وہ ہر چیز پر قادر ہے۔',
  ),
  KalimaEntry(
    number: 5,
    titleUr: 'پانچواں کلمہ استغفار',
    arabic: 'أَسْتَغْفِرُ اللَّهَ رَبِّي مِنْ كُلِّ ذَنْبٍ أَذْنَبْتُهُ عَمَدًا أَوْ خَطَأً سِرًّا أَوْ عَلَانِيَةً وَأَتُوبُ إِلَيْهِ مِنَ الذَّنْبِ الَّذِي أَعْلَمُ وَمِنَ الذَّنْبِ الَّذِي لَا أَعْلَمُ، إِنَّكَ أَنْتَ عَلَّامُ الْغُيُوبِ وَسَتَّارُ الْعُيُوبِ وَغَفَّارُ الذُّنُوبِ وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ الْعَلِيِّ الْعَظِيمِ',
    urdu: 'میں اپنے رب اللہ سے ہر اس گناہ کی معافی مانگتا ہوں جو میں نے جان بوجھ کر یا بھول چوک سے، چھپ کر یا کھلم کھلا کیا، اور اس کی بارگاہ میں توبہ کرتا ہوں۔',
  ),
  KalimaEntry(
    number: 6,
    titleUr: 'چھٹا کلمہ ردِ کفر',
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ أَنْ أُشْرِكَ بِكَ شَيْئًا وَأَنَا أَعْلَمُ بِهِ وَأَسْتَغْفِرُكَ لِمَا لَا أَعْلَمُ بِهِ تُبْتُ عَنْهُ وَتَبَرَّأْتُ مِنَ الْكُفْرِ وَالشِّرْكِ وَالْكِذْبِ وَالْغِيبَةِ وَالْبِدْعَةِ وَالنَّمِيمَةِ وَالْفَوَاحِشِ وَالْبُهْتَانِ وَالْمَعَاصِي كُلِّهَا وَأَسْلَمْتُ وَأَقُولُ لَا إِلٰهَ إِلَّا اللَّهُ مُحَمَّدٌ رَسُولُ اللَّهِ',
    urdu: 'اے اللہ! میں تیری پناہ مانگتا ہوں اس بات سے کہ تیرے ساتھ کسی کو جان بوجھ کر شریک ٹھہراؤں، اور جس کا مجھے علم نہیں اس سے معافی مانگتا ہوں، میں کفر و شرک اور تمام گناہوں سے توبہ کرتا ہوں اور اسلام لاتا ہوں اور کہتا ہوں اللہ کے سوا کوئی معبود نہیں، حضرت محمد ﷺ اللہ کے رسول ہیں۔',
  ),
];

const List<SacredNameEntry> kAllahNames = [
  SacredNameEntry(number: 1, arabic: 'الرَّحْمٰنُ', urdu: 'الرحمٰن', meaningUr: 'بے حد مہربان'),
  SacredNameEntry(number: 2, arabic: 'الرَّحِيمُ', urdu: 'الرحیم', meaningUr: 'نہایت رحم فرمانے والا'),
  SacredNameEntry(number: 3, arabic: 'الْمَلِكُ', urdu: 'الملک', meaningUr: 'حقیقی بادشاہ'),
  SacredNameEntry(number: 4, arabic: 'الْقُدُّوسُ', urdu: 'القدوس', meaningUr: 'نہایت پاک ذات'),
  SacredNameEntry(number: 5, arabic: 'السَّلَامُ', urdu: 'السلام', meaningUr: 'سلامتی دینے والا'),
  SacredNameEntry(number: 6, arabic: 'الْمُؤْمِنُ', urdu: 'المؤمن', meaningUr: 'امن عطا فرمانے والا'),
  SacredNameEntry(number: 7, arabic: 'الْمُهَيْمِنُ', urdu: 'المہیمن', meaningUr: 'نگہبان'),
  SacredNameEntry(number: 8, arabic: 'الْعَزِيزُ', urdu: 'العزیز', meaningUr: 'غالب اور عزت والا'),
  SacredNameEntry(number: 9, arabic: 'الْجَبَّارُ', urdu: 'الجبار', meaningUr: 'زبردست قدرت والا'),
  SacredNameEntry(number: 10, arabic: 'الْمُتَكَبِّرُ', urdu: 'المتکبر', meaningUr: 'بڑائی اور کبریائی والا'),
  SacredNameEntry(number: 11, arabic: 'الْخَالِقُ', urdu: 'الخالق', meaningUr: 'پیدا کرنے والا'),
  SacredNameEntry(number: 12, arabic: 'الْغَفَّارُ', urdu: 'الغفار', meaningUr: 'بہت بخشنے والا'),
  SacredNameEntry(number: 13, arabic: 'الرَّزَّاقُ', urdu: 'الرزاق', meaningUr: 'رزق دینے والا'),
  SacredNameEntry(number: 14, arabic: 'الْفَتَّاحُ', urdu: 'الفتاح', meaningUr: 'مشکلیں کھولنے والا'),
  SacredNameEntry(number: 15, arabic: 'الْعَلِيمُ', urdu: 'العلیم', meaningUr: 'سب کچھ جاننے والا'),
  SacredNameEntry(number: 16, arabic: 'اللَّطِيفُ', urdu: 'اللطیف', meaningUr: 'باریک بین و مہربان'),
  SacredNameEntry(number: 17, arabic: 'الشَّافِي', urdu: 'الشافی', meaningUr: 'شفا عطا فرمانے والا'),
  SacredNameEntry(number: 18, arabic: 'الْكَرِيمُ', urdu: 'الکریم', meaningUr: 'بے انتہا کرم فرمانے والا'),
  SacredNameEntry(number: 19, arabic: 'الْمُجِيبُ', urdu: 'المجیب', meaningUr: 'دعائیں قبول فرمانے والا'),
  SacredNameEntry(number: 20, arabic: 'الْوَدُودُ', urdu: 'الودود', meaningUr: 'بے حد محبت فرمانے والا'),
];

const List<SacredNameEntry> kProphetNames = [
  SacredNameEntry(number: 1, arabic: 'مُحَمَّدٌ ﷺ', urdu: 'محمد ﷺ', meaningUr: 'بہت تعریف کیے گئے'),
  SacredNameEntry(number: 2, arabic: 'أَحْمَدُ ﷺ', urdu: 'احمد ﷺ', meaningUr: 'سب سے زیادہ حمد کرنے والے'),
  SacredNameEntry(number: 3, arabic: 'حَامِدٌ ﷺ', urdu: 'حامد ﷺ', meaningUr: 'اللہ کی تعریف کرنے والے'),
  SacredNameEntry(number: 4, arabic: 'مَحْمُودٌ ﷺ', urdu: 'محمود ﷺ', meaningUr: 'پسندیدہ و قابلِ ستائش'),
  SacredNameEntry(number: 5, arabic: 'رَسُولُ اللَّهِ ﷺ', urdu: 'رسول اللہ ﷺ', meaningUr: 'اللہ کے پیغمبر'),
  SacredNameEntry(number: 6, arabic: 'خَاتَمُ النَّبِيِّينَ ﷺ', urdu: 'خاتم النبیین ﷺ', meaningUr: 'آخری نبی'),
  SacredNameEntry(number: 7, arabic: 'رَحْمَةٌ لِّلْعَالَمِينَ ﷺ', urdu: 'رحمۃ للعالمین ﷺ', meaningUr: 'تمام جہانوں کے لیے رحمت'),
  SacredNameEntry(number: 8, arabic: 'سِرَاجٌ مُنِيرٌ ﷺ', urdu: 'سراج منیر ﷺ', meaningUr: 'روشن چراغ'),
  SacredNameEntry(number: 9, arabic: 'شَافِعٌ ﷺ', urdu: 'شافع ﷺ', meaningUr: 'شفاعت فرمانے والے'),
  SacredNameEntry(number: 10, arabic: 'صَادِقٌ ﷺ', urdu: 'صادق ﷺ', meaningUr: 'سچ بولنے والے'),
  SacredNameEntry(number: 11, arabic: 'أَمِينٌ ﷺ', urdu: 'امین ﷺ', meaningUr: 'امانت دار'),
  SacredNameEntry(number: 12, arabic: 'مُصْطَفَىٰ ﷺ', urdu: 'مصطفیٰ ﷺ', meaningUr: 'برگزیدہ و چنے ہوئے'),
];

const List<ManzilSection> kManzilSections = [
  ManzilSection('سورۃ الفاتحہ', 1, 1, 'مکمل سورت (آیت 1 تا 7)'),
  ManzilSection('سورۃ البقرۃ (ابتدائی آیات)', 2, 1, 'آیت 1 تا 5'),
  ManzilSection('آیت الکرسی و ما بعد', 2, 255, 'آیت 255 تا 257'),
  ManzilSection('سورۃ البقرۃ (آخری آیات)', 2, 284, 'آیت 284 تا 286'),
  ManzilSection('سورۃ آل عمران', 3, 18, 'آیت 18، 26، 27'),
  ManzilSection('سورۃ الأعراف', 7, 54, 'آیت 54 تا 56'),
  ManzilSection('سورۃ الإسراء', 17, 110, 'آیت 110 تا 111'),
  ManzilSection('سورۃ المؤمنون', 23, 115, 'آیت 115 تا 118'),
  ManzilSection('سورۃ الصافات', 37, 1, 'آیت 1 تا 11'),
  ManzilSection('سورۃ الرحمن', 55, 33, 'آیت 33 تا 40'),
  ManzilSection('سورۃ الحشر (آخری آیات)', 59, 21, 'آیت 21 تا 24'),
  ManzilSection('معوذتین و اخلاص (چار قل)', 109, 1, 'کافرون، اخلاص، فلق، ناس'),
];

const List<String> kDailyNaseehats = [
  'ہر نماز کو وقت پر ادا کرنے کی عادت ڈالیں، یہی دنیا اور آخرت کی کامیابی کی کنجی ہے۔',
  'والدین کی خدمت اور ان سے نرم لہجے میں بات کرنا جنت کے دروازوں میں سے ایک بڑا دروازہ ہے۔',
  'روزانہ کم از کم ایک رکوع قرآنِ پاک ترجمے کے ساتھ پڑھیں، دل کو عجیب سکون ملے گا۔',
  'غیبت، جھوٹ اور حسد سے بچیں، کیونکہ یہ نیکیاں اس طرح کھا جاتے ہیں جیسے آگ لکڑی کو۔',
  'جب بھی کوئی نعمت ملے تو دل سے «الحمد للہ» کہیں، شکر کرنے سے نعمتیں بڑھتی ہیں۔',
];
