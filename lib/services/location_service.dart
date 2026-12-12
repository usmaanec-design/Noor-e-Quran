import 'dart:convert';
import 'package:http/http.dart' as http;

class CityPreset {
  final String name;
  final String nameUr;
  final double lat;
  final double lon;

  const CityPreset(this.name, this.nameUr, this.lat, this.lon);
}

const List<CityPreset> kPopularCities = [
  CityPreset('Lahore, Pakistan', 'لاہور، پاکستان', 31.5204, 74.3587),
  CityPreset('Karachi, Pakistan', 'کراچی، پاکستان', 24.8607, 67.0011),
  CityPreset('Islamabad, Pakistan', 'اسلام آباد، پاکستان', 33.6844, 73.0479),
  CityPreset('Rawalpindi, Pakistan', 'راولپنڈی، پاکستان', 33.5651, 73.0169),
  CityPreset('Multan, Pakistan', 'ملتان، پاکستان', 30.1575, 71.5249),
  CityPreset('Faisalabad, Pakistan', 'فیصل آباد، پاکستان', 31.4504, 73.1350),
  CityPreset('Peshawar, Pakistan', 'پشاور، پاکستان', 34.0151, 71.5249),
  CityPreset('Quetta, Pakistan', 'کوئٹہ، پاکستان', 30.1798, 66.9750),
  CityPreset('Makkah, Saudi Arabia', 'مکہ مکرمہ، سعودی عرب', 21.4225, 39.8262),
  CityPreset('Madinah, Saudi Arabia', 'مدینہ منورہ، سعودی عرب', 24.5247, 39.5692),
  CityPreset('Riyadh, Saudi Arabia', 'ریاض، سعودی عرب', 24.7136, 46.6753),
  CityPreset('Jeddah, Saudi Arabia', 'جدہ، سعودی عرب', 21.4858, 39.1925),
  CityPreset('Dubai, UAE', 'دبئی، یو اے ای', 25.2048, 55.2708),
  CityPreset('London, UK', 'لندن، برطانیہ', 51.5072, -0.1276),
];

class LocationService {
  static Future<({String city, double lat, double lon})?> detectAutoLocation() async {
    // Try ipwho.is first (no API key, CORS-friendly, fast)
    try {
      final resp = await http
          .get(Uri.parse('https://ipwho.is/'))
          .timeout(const Duration(seconds: 6));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        if (data['success'] == true) {
          final city = (data['city'] as String? ?? '').trim();
          final country = (data['country'] as String? ?? '').trim();
          final lat = (data['latitude'] as num?)?.toDouble();
          final lon = (data['longitude'] as num?)?.toDouble();
          if (lat != null && lon != null) {
            final label = city.isNotEmpty
                ? (country.isNotEmpty ? '$city, $country' : city)
                : (country.isNotEmpty ? country : 'Detected Location');
            return (city: label, lat: lat, lon: lon);
          }
        }
      }
    } catch (_) {}

    // Fallback: ipapi.co
    try {
      final resp = await http
          .get(Uri.parse('https://ipapi.co/json/'))
          .timeout(const Duration(seconds: 6));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final city = (data['city'] as String? ?? '').trim();
        final country = (data['country_name'] as String? ?? '').trim();
        final lat = (data['latitude'] as num?)?.toDouble();
        final lon = (data['longitude'] as num?)?.toDouble();
        if (lat != null && lon != null) {
          return (city: '$city, $country', lat: lat, lon: lon);
        }
      }
    } catch (_) {}

    return null;
  }
}
