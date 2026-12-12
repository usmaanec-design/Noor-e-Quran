import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Silky tactile bounce animation on tap for luxury cards and buttons
class AnimatedTapScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final BorderRadius? borderRadius;

  const AnimatedTapScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
    this.borderRadius,
  });

  @override
  State<AnimatedTapScale> createState() => _AnimatedTapScaleState();
}

class _AnimatedTapScaleState extends State<AnimatedTapScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// Smooth staggered entrance animation for cards & grid items
class StaggeredFadeSlide extends StatelessWidget {
  final int index;
  final Widget child;

  const StaggeredFadeSlide({
    super.key,
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final delayMs = (index * 45).clamp(0, 360);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 340 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, c) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 14),
            child: c,
          ),
        );
      },
      child: child,
    );
  }
}

/// Subtle Islamic 8-point geometric star pattern for Hero headers & banners
class IslamicPatternPainter extends CustomPainter {
  final Color color;

  const IslamicPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    const step = 46.0;
    for (double y = -step; y < size.height + step; y += step) {
      for (double x = -step; x < size.width + step; x += step) {
        _drawStar(canvas, Offset(x, y), 14, paint);
      }
    }
  }

  void _drawStar(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4);
      final rad = i.isEven ? r : r * 0.45;
      final pt = Offset(c.dx + rad * math.cos(angle), c.dy + rad * math.sin(angle));
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant IslamicPatternPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Gorgeous Floral & Arabesque Ornament Frame (پھولوں کا خوبصورت فریم)
/// Used on Quran Mushaf Surah Headers and Next-Sipara Completion Banners!
class FloralOrnamentPainter extends CustomPainter {
  final Color accentColor;
  final Color goldColor;

  const FloralOrnamentPainter({
    required this.accentColor,
    this.goldColor = AppColors.gold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final borderPaint = Paint()
      ..color = goldColor.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final innerBorderPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Double ornamental frame
    final outerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(6, 6, size.width - 12, size.height - 12),
      const Radius.circular(18),
    );
    final innerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(12, 12, size.width - 24, size.height - 24),
      const Radius.circular(14),
    );
    canvas.drawRRect(outerRect, borderPaint);
    canvas.drawRRect(innerRect, innerBorderPaint);

    // Paint 4 corner floral rosettes + 2 side floral blossoms
    final corners = [
      const Offset(24, 24),
      Offset(size.width - 24, 24),
      Offset(24, size.height - 24),
      Offset(size.width - 24, size.height - 24),
    ];
    for (final c in corners) {
      _drawLotusFlower(canvas, c, 12.5);
    }

    // Side center blossoms for rich floral framing
    _drawLotusFlower(canvas, Offset(20, size.height / 2), 9.5);
    _drawLotusFlower(canvas, Offset(size.width - 20, size.height / 2), 9.5);
  }

  void _drawLotusFlower(Canvas canvas, Offset center, double radius) {
    final petalPaint = Paint()
      ..color = goldColor.withValues(alpha: 0.34)
      ..style = PaintingStyle.fill;
    final petalStroke = Paint()
      ..color = goldColor.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    final leafPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.28)
      ..style = PaintingStyle.fill;

    // 8 petals around center
    for (int i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      final oval = Rect.fromCenter(
        center: Offset(0, -radius * 0.55),
        width: radius * 0.48,
        height: radius * 0.95,
      );
      canvas.drawOval(oval, i.isEven ? petalPaint : leafPaint);
      canvas.drawOval(oval, petalStroke);
      canvas.restore();
    }

    // Golden center pearl
    canvas.drawCircle(
      center,
      radius * 0.24,
      Paint()..color = goldColor,
    );
  }

  @override
  bool shouldRepaint(covariant FloralOrnamentPainter oldDelegate) =>
      oldDelegate.accentColor != accentColor || oldDelegate.goldColor != goldColor;
}
