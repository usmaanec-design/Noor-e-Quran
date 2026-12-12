import 'dart:math' as math;
import '../models/quran_models.dart';

class PrayerTimeService {
  static double _degToRad(double d) => d * math.pi / 180.0;
  static double _radToDeg(double r) => r * 180.0 / math.pi;

  static double _fixAngle(double a) {
    a = a - 360.0 * (a / 360.0).floor();
    return a < 0 ? a + 360.0 : a;
  }

  static double _fixHour(double a) {
    a = a - 24.0 * (a / 24.0).floor();
    return a < 0 ? a + 24.0 : a;
  }

  static double _julianDate(int year, int month, int day) {
    if (month <= 2) {
      year -= 1;
      month += 12;
    }
    final a = (year / 100.0).floor();
    final b = 2 - a + (a / 4.0).floor();
    return (365.25 * (year + 4716)).floor() +
        (30.6001 * (month + 1)).floor() +
        day +
        b -
        1524.5;
  }

  static ({double decl, double eqt}) _sunPosition(double jd) {
    final d = jd - 2451545.0;
    final g = _fixAngle(357.529 + 0.98560028 * d);
    final q = _fixAngle(280.459 + 0.98564736 * d);
    final l = _fixAngle(
      q + 1.915 * math.sin(_degToRad(g)) + 0.020 * math.sin(_degToRad(2 * g)),
    );
    final e = 23.439 - 0.00000036 * d;
    final ra = _radToDeg(
          math.atan2(
            math.cos(_degToRad(e)) * math.sin(_degToRad(l)),
            math.cos(_degToRad(l)),
          ),
        ) /
        15.0;
    final eqt = q / 15.0 - _fixHour(ra);
    final decl = _radToDeg(
      math.asin(math.sin(_degToRad(e)) * math.sin(_degToRad(l))),
    );
    return (decl: decl, eqt: eqt);
  }

  static double _sunAngleTime(double angle, double jd, double lat, bool ccw) {
    final decl = _sunPosition(jd).decl;
    final noon = _fixHour(12 - _sunPosition(jd).eqt);
    final cosVal = (-math.sin(_degToRad(angle)) -
            math.sin(_degToRad(decl)) * math.sin(_degToRad(lat))) /
        (math.cos(_degToRad(decl)) * math.cos(_degToRad(lat)));
    final t = _radToDeg(math.acos(cosVal.clamp(-1.0, 1.0))) / 15.0;
    return noon + (ccw ? -t : t);
  }

  static double _asrTime(double factor, double jd, double lat) {
    final decl = _sunPosition(jd).decl;
    final angle = -_radToDeg(
      math.atan(1.0 / (factor + math.tan(_degToRad((lat - decl).abs())))),
    );
    return _sunAngleTime(angle, jd, lat, false);
  }

  static DateTime _hoursToDate(DateTime base, double hours) {
    final fixed = _fixHour(hours);
    final h = fixed.floor();
    final m = ((fixed - h) * 60).round();
    return DateTime(base.year, base.month, base.day, h, 0)
        .add(Duration(minutes: m));
  }

  static List<PrayerTimeItem> calculateForDate(
    DateTime date, {
    required double latitude,
    required double longitude,
    String asrMethod = 'Hanafi',
  }) {
    final tzOffset = date.timeZoneOffset.inMinutes / 60.0;
    final jd = _julianDate(date.year, date.month, date.day) - longitude / (15.0 * 24.0);
    final eqt = _sunPosition(jd + 0.5).eqt;
    final dhuhr = _fixHour(12 - eqt) + tzOffset - longitude / 15.0;

    // Karachi angles: Fajr 18°, Isha 18°
    final fajr = _sunAngleTime(18.0, jd + 5 / 24.0, latitude, true) + tzOffset - longitude / 15.0;
    final sunrise = _sunAngleTime(0.833, jd + 6 / 24.0, latitude, true) + tzOffset - longitude / 15.0;
    final asrFactor = asrMethod == 'Hanafi' ? 2.0 : 1.0;
    final asr = _asrTime(asrFactor, jd + 13 / 24.0, latitude) + tzOffset - longitude / 15.0;
    final maghrib = _sunAngleTime(0.833, jd + 18 / 24.0, latitude, false) + tzOffset - longitude / 15.0;
    final isha = _sunAngleTime(18.0, jd + 18 / 24.0, latitude, false) + tzOffset - longitude / 15.0;

    return [
      PrayerTimeItem(key: 'Fajr', nameUr: 'فجر', nameAr: 'الفجر', time: _hoursToDate(date, fajr)),
      PrayerTimeItem(key: 'Sunrise', nameUr: 'طلوعِ آفتاب', nameAr: 'الشروق', time: _hoursToDate(date, sunrise), isFard: false),
      PrayerTimeItem(key: 'Dhuhr', nameUr: 'ظہر', nameAr: 'الظهر', time: _hoursToDate(date, dhuhr)),
      PrayerTimeItem(key: 'Asr', nameUr: 'عصر', nameAr: 'العصر', time: _hoursToDate(date, asr)),
      PrayerTimeItem(key: 'Maghrib', nameUr: 'مغرب', nameAr: 'المغرب', time: _hoursToDate(date, maghrib)),
      PrayerTimeItem(key: 'Isha', nameUr: 'عشاء', nameAr: 'العشاء', time: _hoursToDate(date, isha)),
    ];
  }

  static ({PrayerTimeItem next, Duration remaining}) getNextPrayer(
    List<PrayerTimeItem> todayPrayers,
    DateTime now,
  ) {
    for (final p in todayPrayers) {
      if (p.isFard && p.time.isAfter(now)) {
        return (next: p, remaining: p.time.difference(now));
      }
    }
    final tomorrowFajr = PrayerTimeItem(
      key: 'Fajr',
      nameUr: 'فجر',
      nameAr: 'الفجر',
      time: todayPrayers.first.time.add(const Duration(days: 1)),
    );
    return (next: tomorrowFajr, remaining: tomorrowFajr.time.difference(now));
  }

  static String formatHijriApprox(DateTime date) {
    final jd = ((1461 * (date.year + 4800 + ((date.month - 14) / 12).truncate())) / 4).truncate() +
        ((367 * (date.month - 2 - 12 * (((date.month - 14) / 12).truncate()))) / 12).truncate() -
        ((3 * (((date.year + 4900 + ((date.month - 14) / 12).truncate()) / 100).truncate())) / 4).truncate() +
        date.day -
        32075;
    int l = jd - 1948440 + 10632;
    final n = ((l - 1) / 10631).truncate();
    l = l - 10631 * n + 354;
    final j = (((10985 - l) / 5316).truncate()) * (((50 * l) / 17719).truncate()) +
        ((l / 5670).truncate()) * (((43 * l) / 15238).truncate());
    l = l -
        (((30 - j) / 15).truncate()) * (((17719 * j) / 50).truncate()) -
        ((j / 16).truncate()) * (((15238 * j) / 43).truncate()) +
        29;
    final m = ((24 * l) / 709).truncate();
    final d = l - ((709 * m) / 24).truncate();
    final y = 30 * n + j - 30;

    const monthsUr = [
      'محرم',
      'صفر',
      'ربیع الاول',
      'ربیع الثانی',
      'جمادی الاول',
      'جمادی الثانی',
      'رجب',
      'شعبان',
      'رمضان',
      'شوال',
      'ذوالقعدہ',
      'ذوالحجہ',
    ];
    final monthName = monthsUr[(m - 1).clamp(0, 11)];
    return '$d $monthName $y ہجری';
  }
}
