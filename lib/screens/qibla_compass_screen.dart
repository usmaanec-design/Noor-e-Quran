import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

/// Real-Time Accurate Qibla Compass Screen
/// - Uses Geolocator for live GPS coordinates with graceful runtime permission handling.
/// - Uses FlutterCompass magnetometer stream with circular low-pass filtering (no 0°/360° jitter).
/// - Calculates exact spherical trigonometry bearing & Haversine distance to the Kaaba (21.4225, 39.8262).
/// - Provides haptic feedback & emerald glow when aligned within ±3° of Qibla.
class QiblaCompassScreen extends StatefulWidget {
  const QiblaCompassScreen({super.key});

  /// Exact spherical trigonometry bearing from (lat, lon) to the Holy Kaaba (21.4225° N, 39.8262° E).
  static double calculateQiblaBearing(double lat, double lon) {
    const double kaabaLat = 21.4225 * math.pi / 180.0;
    const double kaabaLon = 39.8262 * math.pi / 180.0;
    final double userLat = lat * math.pi / 180.0;
    final double userLon = lon * math.pi / 180.0;
    final double dLon = kaabaLon - userLon;

    final double y = math.sin(dLon);
    final double x = math.cos(userLat) * math.tan(kaabaLat) -
        math.sin(userLat) * math.cos(dLon);
    final double bearingRad = math.atan2(y, x);
    return (bearingRad * 180.0 / math.pi + 360.0) % 360.0;
  }

  /// Great-circle Haversine distance in kilometers to Makkah (Kaaba).
  static double calculateDistanceToMakkahKm(double lat, double lon) {
    const double earthRadiusKm = 6371.0;
    final double dLat = (21.4225 - lat) * math.pi / 180.0;
    final double dLon = (39.8262 - lon) * math.pi / 180.0;
    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat * math.pi / 180.0) *
            math.cos(21.4225 * math.pi / 180.0) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  @override
  State<QiblaCompassScreen> createState() => _QiblaCompassScreenState();
}

class _QiblaCompassScreenState extends State<QiblaCompassScreen> {
  // Location state
  bool _loadingLocation = true;
  String? _locationWarning;
  bool _locationServiceDisabled = false;
  bool _permissionDeniedForever = false;
  double? _lat;
  double? _lon;
  String _cityLabel = '';

  // Compass sensor & circular low-pass filter state
  StreamSubscription<CompassEvent>? _compassSub;
  bool _hasCompassSensor = false;
  double _smoothHeading = 0.0;
  double _sinSum = 0.0;
  double _cosSum = 1.0;
  bool _filterInitialized = false;
  double? _sensorAccuracy;
  bool _wasAligned = false;

  // Low-pass smoothing factor (0.08 = very smooth, 0.25 = snappier)
  static const double _lowPassAlpha = 0.16;

  @override
  void initState() {
    super.initState();
    final s = context.read<AppState>().settings;
    _lat = s.latitude;
    _lon = s.longitude;
    _cityLabel = s.cityName;
    _initLocation();
    _initCompassSensor();
  }

  @override
  void dispose() {
    _compassSub?.cancel();
    super.dispose();
  }

  Future<void> _initLocation() async {
    setState(() {
      _loadingLocation = true;
      _locationWarning = null;
      _locationServiceDisabled = false;
      _permissionDeniedForever = false;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        setState(() {
          _loadingLocation = false;
          _locationServiceDisabled = true;
          _locationWarning =
              'GPS / Location service band hai. Durust Qibla ke liye GPS on karein (filhal saved city istemal ho rahi hai).';
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        if (!mounted) return;
        setState(() {
          _loadingLocation = false;
          _locationWarning =
              'Location permission nahi mili. Durust GPS Qibla ke liye permission allow karein.';
        });
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        setState(() {
          _loadingLocation = false;
          _permissionDeniedForever = true;
          _locationWarning =
              'Location permission permanently denied hai. App Settings mein ja kar Location allow karein.';
        });
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      if (!mounted) return;
      final appState = context.read<AppState>();
      setState(() {
        _lat = pos.latitude;
        _lon = pos.longitude;
        _cityLabel = appState.settings.cityName;
        _loadingLocation = false;
        _locationWarning = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingLocation = false;
        _locationWarning =
            'Live GPS signal nahi mil saka — saved location (${_cityLabel.isEmpty ? "Default" : _cityLabel}) istemal ho rahi hai.';
      });
    }
  }

  void _initCompassSensor() {
    if (kIsWeb) {
      _hasCompassSensor = false;
      return;
    }
    final stream = FlutterCompass.events;
    if (stream == null) {
      _hasCompassSensor = false;
      return;
    }

    _hasCompassSensor = true;
    _compassSub = stream.listen((event) {
      final rawHeading = event.heading;
      if (rawHeading == null || !mounted) return;

      final normalized = (rawHeading + 360.0) % 360.0;
      final rad = normalized * math.pi / 180.0;

      // Circular low-pass filter on (sin, cos) vector avoids 359° <-> 0° jump!
      if (!_filterInitialized) {
        _sinSum = math.sin(rad);
        _cosSum = math.cos(rad);
        _filterInitialized = true;
      } else {
        _sinSum = _lowPassAlpha * math.sin(rad) + (1 - _lowPassAlpha) * _sinSum;
        _cosSum = _lowPassAlpha * math.cos(rad) + (1 - _lowPassAlpha) * _cosSum;
      }

      final filteredDeg =
          (math.atan2(_sinSum, _cosSum) * 180.0 / math.pi + 360.0) % 360.0;

      _updateHeadingAndCheckAlignment(filteredDeg, accuracy: event.accuracy);
    });
  }

  void _updateHeadingAndCheckAlignment(double headingDeg, {double? accuracy}) {
    final lat = _lat ?? 31.5204;
    final lon = _lon ?? 74.3587;
    final qiblaBearing = QiblaCompassScreen.calculateQiblaBearing(lat, lon);
    final diff = _shortestAngleDiff(qiblaBearing, headingDeg).abs();
    final aligned = diff <= 3.0;

    if (aligned && !_wasAligned) {
      HapticFeedback.mediumImpact();
    }
    _wasAligned = aligned;

    setState(() {
      _smoothHeading = headingDeg;
      if (accuracy != null) _sensorAccuracy = accuracy;
    });
  }

  /// Shortest signed angle from current heading to target bearing in [-180, +180].
  static double _shortestAngleDiff(double targetDeg, double currentDeg) {
    return ((targetDeg - currentDeg + 540.0) % 360.0) - 180.0;
  }

  bool get _needsCalibration {
    if (!_hasCompassSensor) return false;
    final acc = _sensorAccuracy;
    if (acc == null) return false;
    return acc < 0 || acc > 20;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lat = _lat ?? 31.5204;
    final lon = _lon ?? 74.3587;
    final qiblaBearing = QiblaCompassScreen.calculateQiblaBearing(lat, lon);
    final distanceKm = QiblaCompassScreen.calculateDistanceToMakkahKm(lat, lon);
    final signedDiff = _shortestAngleDiff(qiblaBearing, _smoothHeading);
    final isAligned = signedDiff.abs() <= 3.0;

    final bgColor = isDark ? const Color(0xFF061A16) : const Color(0xFFF2F8F5);
    final cardColor = isDark ? const Color(0xFF0D2822) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text(
          'قبلہ رخ کمپاس (Qibla Compass)',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh GPS Location',
            icon: const Icon(Icons.my_location_rounded),
            onPressed: _initLocation,
          ),
          IconButton(
            tooltip: 'Compass Calibration Guide',
            icon: const Icon(Icons.tune_rounded),
            onPressed: _showCalibrationDialog,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            // Permission / GPS Status Prompt (if needed)
            if (_locationWarning != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFD97706).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFD97706).withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_off_rounded,
                            color: Color(0xFFD97706), size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _locationWarning!,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        if (_locationServiceDisabled)
                          OutlinedButton.icon(
                            onPressed: () => Geolocator.openLocationSettings(),
                            icon: const Icon(Icons.gps_fixed_rounded, size: 16),
                            label: const Text('Enable GPS'),
                          ),
                        if (_permissionDeniedForever)
                          OutlinedButton.icon(
                            onPressed: () => Geolocator.openAppSettings(),
                            icon: const Icon(Icons.settings_rounded, size: 16),
                            label: const Text('App Settings'),
                          ),
                        FilledButton.icon(
                          onPressed: _initLocation,
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: const Text('Retry GPS'),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF0F766E),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            // Low Accuracy Calibration Tip Banner
            if (_needsCalibration)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0284C7).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF0284C7).withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.screen_rotation_rounded,
                        color: Color(0xFF0284C7), size: 20),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Compass accuracy kam hai — phone ko hawa mein "8" (figure-8) ki shakl mein 2-3 baar ghumayein.',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),

            // Alignment Status Pill
            Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                decoration: BoxDecoration(
                  color: isAligned
                      ? const Color(0xFF059669)
                      : (isDark ? const Color(0xFF10312A) : Colors.white),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isAligned
                        ? AppColors.gold
                        : AppColors.gold.withValues(alpha: 0.45),
                    width: isAligned ? 1.8 : 1.1,
                  ),
                  boxShadow: [
                    if (isAligned)
                      BoxShadow(
                        color: const Color(0xFF10B981).withValues(alpha: 0.45),
                        blurRadius: 18,
                        spreadRadius: 1,
                      ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isAligned
                          ? Icons.verified_rounded
                          : Icons.explore_rounded,
                      size: 18,
                      color: isAligned ? Colors.white : const Color(0xFF0F766E),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isAligned
                          ? 'قبلہ رخ بالکل درست ہے! (Aligned ±3°)'
                          : signedDiff > 0
                              ? 'دائیں جانب ${signedDiff.abs().toStringAsFixed(0)}° گھمائیں (Turn Right)'
                              : 'بائیں جانب ${signedDiff.abs().toStringAsFixed(0)}° گھمائیں (Turn Left)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: isAligned
                            ? Colors.white
                            : (isDark ? Colors.white : const Color(0xFF0B3B38)),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 22),

            // Detailed Circular Islamic Compass Dial with Glowing Alignment Aura
            Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                width: 296,
                height: 296,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: isAligned
                          ? const Color(0xFF10B981).withValues(alpha: 0.45)
                          : Colors.black.withValues(alpha: isDark ? 0.45 : 0.12),
                      blurRadius: isAligned ? 34 : 20,
                      spreadRadius: isAligned ? 6 : 1,
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Fixed Top Indicator Triangle (Phone Top Direction)
                    Positioned(
                      top: 2,
                      child: Icon(
                        Icons.arrow_drop_down_rounded,
                        size: 32,
                        color: isAligned
                            ? const Color(0xFF10B981)
                            : AppColors.gold,
                      ),
                    ),

                    // Rotating Compass Dial (rotates opposite to device heading so N points true North)
                    Transform.rotate(
                      angle: -_smoothHeading * math.pi / 180.0,
                      child: SizedBox(
                        width: 274,
                        height: 274,
                        child: CustomPaint(
                          painter: _QiblaDialPainter(
                            isDark: isDark,
                            isAligned: isAligned,
                          ),
                        ),
                      ),
                    ),

                    // Glowing Emerald/Gold Kaaba Needle pointing to exact Qibla bearing relative to heading
                    Transform.rotate(
                      angle: (qiblaBearing - _smoothHeading) * math.pi / 180.0,
                      child: SizedBox(
                        width: 240,
                        height: 240,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CustomPaint(
                              size: const Size(240, 240),
                              painter: _KaabaNeedlePainter(isAligned: isAligned),
                            ),
                            // Kaaba Emblem near needle tip
                            Positioned(
                              top: 22,
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF111827),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isAligned
                                        ? const Color(0xFF34D399)
                                        : AppColors.gold,
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: (isAligned
                                              ? const Color(0xFF10B981)
                                              : AppColors.gold)
                                          .withValues(alpha: 0.55),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      height: 3.5,
                                      width: 22,
                                      color: AppColors.gold,
                                    ),
                                    const SizedBox(height: 5),
                                    const Icon(
                                      Icons.mosque_rounded,
                                      size: 12,
                                      color: AppColors.goldSoft,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Center Golden Pivot Cap
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const RadialGradient(
                          colors: [Color(0xFFFFF3C4), AppColors.gold, Color(0xFF926C15)],
                        ),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Web / No-Magnetometer Interactive Preview Control
            if (!_hasCompassSensor) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF0F766E).withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Compass Preview (Browser Mode)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${_smoothHeading.toStringAsFixed(0)}°',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F766E),
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      min: 0,
                      max: 359,
                      value: _smoothHeading.clamp(0, 359),
                      activeColor: const Color(0xFF0F766E),
                      onChanged: (v) => _updateHeadingAndCheckAlignment(v),
                    ),
                    const Text(
                      'Mobile phone par real-time magnetometer sensor khud-bakhud chalega.',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 18),

            // Info Grid: Qibla Angle & Distance to Makkah
            Row(
              children: [
                Expanded(
                  child: _QiblaInfoCard(
                    cardColor: cardColor,
                    icon: Icons.explore_rounded,
                    label: 'قبلہ زاویہ (Qibla Angle)',
                    value: '${qiblaBearing.toStringAsFixed(1)}°',
                    subValue: _compassDirectionLabel(qiblaBearing),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QiblaInfoCard(
                    cardColor: cardColor,
                    icon: Icons.straighten_rounded,
                    label: 'مکہ مکرمہ فاصلہ',
                    value: '${distanceKm.round()} km',
                    subValue: 'Kaaba: 21.42°N, 39.83°E',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // City & Live Coordinates Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFF0F766E).withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F766E).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: _loadingLocation
                        ? const Padding(
                            padding: EdgeInsets.all(10),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.location_on_rounded,
                            color: Color(0xFF0F766E)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _cityLabel.isEmpty ? 'Current Location' : _cityLabel,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Lat: ${lat.toStringAsFixed(4)}°  •  Lon: ${lon.toStringAsFixed(4)}°',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded,
                        color: Color(0xFF0F766E)),
                    tooltip: 'Update GPS',
                    onPressed: _initLocation,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _compassDirectionLabel(double deg) {
    const dirs = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    return dirs[((deg + 22.5) % 360 ~/ 45) % 8];
  }

  void _showCalibrationDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.screen_rotation_rounded, color: Color(0xFF0F766E)),
            SizedBox(width: 8),
            Text('Compass Calibration', style: TextStyle(fontSize: 17)),
          ],
        ),
        content: const Text(
          '1. Phone ko metal ya magnetic cover se door rakhein.\n'
          '2. Phone ko hawa mein "8" (figure-8) ki shakl mein 2-3 martaba aahista ghumayein.\n'
          '3. Phone ko flat (seedha) pakrein jab tak green glow (±3°) na aa jaye.',
          style: TextStyle(fontSize: 13.5, height: 1.5),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E),
              foregroundColor: Colors.white,
            ),
            child: const Text('Samajh Gaya'),
          ),
        ],
      ),
    );
  }
}

class _QiblaInfoCard extends StatelessWidget {
  final Color cardColor;
  final IconData icon;
  final String label;
  final String value;
  final String subValue;

  const _QiblaInfoCard({
    required this.cardColor,
    required this.icon,
    required this.label,
    required this.value,
    required this.subValue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF0F766E).withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: const Color(0xFF0F766E)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subValue,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}

/// Detailed Islamic Circular Compass Dial Painter (72 ticks + N/E/S/W + degree ring)
class _QiblaDialPainter extends CustomPainter {
  final bool isDark;
  final bool isAligned;

  _QiblaDialPainter({required this.isDark, required this.isAligned});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    // Deep Emerald-Teal Islamic Dial Background
    final bgPaint = Paint()
      ..shader = RadialGradient(
        colors: isAligned
            ? [const Color(0xFF0F766E), const Color(0xFF064E3B), const Color(0xFF022C22)]
            : [const Color(0xFF0D4F45), const Color(0xFF06332C), const Color(0xFF031E1A)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, bgPaint);

    // Outer Golden Bezel
    final bezelPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..color = isAligned ? const Color(0xFF34D399) : AppColors.gold;
    canvas.drawCircle(center, radius, bezelPaint);

    // Inner Subtle Ring
    final innerRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = AppColors.gold.withValues(alpha: 0.35);
    canvas.drawCircle(center, radius - 26, innerRing);

    // 72 Degree Tick Marks (every 5°)
    for (int i = 0; i < 72; i++) {
      final angle = (i * 5 - 90) * math.pi / 180.0;
      final isMajor = i % 18 == 0; // N, E, S, W
      final isMedium = i % 6 == 0; // every 30°
      final tickLen = isMajor ? 14.0 : (isMedium ? 9.5 : 5.0);
      final p1 = Offset(
        center.dx + (radius - 5) * math.cos(angle),
        center.dy + (radius - 5) * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + (radius - 5 - tickLen) * math.cos(angle),
        center.dy + (radius - 5 - tickLen) * math.sin(angle),
      );
      final tickPaint = Paint()
        ..color = isMajor
            ? AppColors.gold
            : Colors.white.withValues(alpha: isMedium ? 0.65 : 0.28)
        ..strokeWidth = isMajor ? 2.2 : (isMedium ? 1.4 : 0.9);
      canvas.drawLine(p1, p2, tickPaint);
    }

    // Cardinal Labels (N, E, S, W)
    const cardinals = [
      ('N', -90.0, Color(0xFFFBBF24)),
      ('E', 0.0, Colors.white70),
      ('S', 90.0, Colors.white70),
      ('W', 180.0, Colors.white70),
    ];

    for (final c in cardinals) {
      final rad = c.$2 * math.pi / 180.0;
      final pos = Offset(
        center.dx + (radius - 38) * math.cos(rad),
        center.dy + (radius - 38) * math.sin(rad),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: c.$1,
          style: TextStyle(
            color: c.$3,
            fontWeight: FontWeight.w900,
            fontSize: c.$1 == 'N' ? 16 : 13.5,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _QiblaDialPainter oldDelegate) =>
      oldDelegate.isAligned != isAligned || oldDelegate.isDark != isDark;
}

/// Glowing Emerald & Gold Qibla Needle Painter
class _KaabaNeedlePainter extends CustomPainter {
  final bool isAligned;

  _KaabaNeedlePainter({required this.isAligned});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Forward Golden/Emerald Needle pointing to Kaaba
    final forwardPath = Path()
      ..moveTo(cx, 54)
      ..lineTo(cx + 9, cy)
      ..lineTo(cx, cy - 8)
      ..lineTo(cx - 9, cy)
      ..close();

    final forwardPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isAligned
            ? [const Color(0xFF6EE7B7), const Color(0xFF10B981)]
            : [const Color(0xFFFFF3C4), AppColors.gold],
      ).createShader(Rect.fromLTWH(cx - 10, 54, 20, cy - 54));
    canvas.drawPath(forwardPath, forwardPaint);

    // Counterweight tail
    final tailPath = Path()
      ..moveTo(cx, size.height - 58)
      ..lineTo(cx + 6, cy)
      ..lineTo(cx - 6, cy)
      ..close();
    final tailPaint = Paint()..color = Colors.white.withValues(alpha: 0.25);
    canvas.drawPath(tailPath, tailPaint);
  }

  @override
  bool shouldRepaint(covariant _KaabaNeedlePainter oldDelegate) =>
      oldDelegate.isAligned != isAligned;
}
