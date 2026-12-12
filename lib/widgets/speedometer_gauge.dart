import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Flagship Red -> Amber -> Yellow -> #7CFC00 Green Speedometer Engagement Arc Gauge
class SpeedometerGauge extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final String centerValue;
  final String centerSub;
  final String topLabel;
  final String bottomLabel;
  final double size;

  const SpeedometerGauge({
    super.key,
    required this.progress,
    required this.centerValue,
    required this.centerSub,
    required this.topLabel,
    required this.bottomLabel,
    this.size = 118,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final clamped = progress.clamp(0.0, 1.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          topLabel,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: cs.onSurface,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: size,
          height: size * 0.92,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(size, size),
                painter: _SpeedometerPainter(
                  progress: clamped,
                  trackColor: cs.outline.withValues(alpha: 0.4),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    centerValue,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: cs.onSurface,
                    ),
                  ),
                  Text(
                    centerSub,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          bottomLabel,
          style: TextStyle(
            fontSize: 10,
            color: cs.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _SpeedometerPainter extends CustomPainter {
  final double progress;
  final Color trackColor;

  _SpeedometerPainter({required this.progress, required this.trackColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 10;
    const strokeWidth = 11.5;

    // 250-degree arc starting from bottom-left (145 deg)
    const startAngle = 145 * math.pi / 180;
    const totalSweep = 250 * math.pi / 180;

    final rect = Rect.fromCircle(center: center, radius: radius);

    // Background track
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, totalSweep, false, trackPaint);

    // Vibrant Red -> Orange -> Yellow -> #7CFC00 Lime -> Green sweep gradient
    final sweep = totalSweep * math.max(0.06, progress);
    final gradient = SweepGradient(
      startAngle: startAngle,
      endAngle: startAngle + totalSweep,
      transform: const GradientRotation(0),
      colors: const [
        Color(0xFFEF4444), // Red
        Color(0xFFF97316), // Orange
        Color(0xFFEAB308), // Yellow
        Color(0xFF7CFC00), // Sharp Lime Green
        Color(0xFF16A34A), // Deep Fresh Green
      ],
    );

    final fgPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweep, false, fgPaint);

    // Glowing needle dot at end of arc
    final dotAngle = startAngle + sweep;
    final dotPos = Offset(
      center.dx + radius * math.cos(dotAngle),
      center.dy + radius * math.sin(dotAngle),
    );
    canvas.drawCircle(dotPos, 6.5, Paint()..color = Colors.white);
    canvas.drawCircle(
      dotPos,
      4.5,
      Paint()..color = progress >= 0.7 ? const Color(0xFF16A34A) : const Color(0xFFF97316),
    );
  }

  @override
  bool shouldRepaint(covariant _SpeedometerPainter old) =>
      old.progress != progress || old.trackColor != trackColor;
}
