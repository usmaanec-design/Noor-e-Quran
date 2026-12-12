import 'package:flutter_test/flutter_test.dart';
import 'package:noor_e_quran_flutter/data/quran_metadata.dart';

void main() {
  test('Quran metadata has all 114 surahs and 30 juz', () {
    expect(kSurahs.length, 114);
    expect(kJuzList.length, 30);
    expect(getSurahMeta(1).nameAr, 'الفاتحة');
    expect(getSurahMeta(114).nameAr, 'الناس');
  });
}
