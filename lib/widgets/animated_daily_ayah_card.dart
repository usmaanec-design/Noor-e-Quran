import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import '../data/quran_metadata.dart';
import '../services/share_service.dart';
import '../theme/app_theme.dart';

/// Light, Serene Islamic Daily Ayah Card inspired by the rotating golden mandala ribbon style:
/// - Soft ivory/cream palette matching the app (no heavy navy block).
/// - Intricate 12-point golden mandala rosette rotating smoothly & continuously.
/// - Compact "قرآن میں کھولیں" pill + tiny circular WhatsApp icon button that shares the full card image + Play Store link.
class AnimatedDailyAyahCard extends StatefulWidget {
  final DailyAyahQuote dailyAyah;
  final Color accent;
  final VoidCallback onOpenInQuran;

  const AnimatedDailyAyahCard({
    super.key,
    required this.dailyAyah,
    required this.accent,
    required this.onOpenInQuran,
  });

  @override
  State<AnimatedDailyAyahCard> createState() => _AnimatedDailyAyahCardState();
}

class _AnimatedDailyAyahCardState extends State<AnimatedDailyAyahCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _mandalaCtrl;
  final GlobalKey _repaintKey = GlobalKey();
  bool _capturing = false;

  @override
  void initState() {
    super.initState();
    _mandalaCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    )..repeat();
  }

  @override
  void dispose() {
    _mandalaCtrl.dispose();
    super.dispose();
  }

  String _buildWhatsAppMessage() {
    final a = widget.dailyAyah;
    return '✨ *آج کی منتخب قرآنی آیت* ✨\n\n'
        '📖 ${a.arabic}\n\n'
        '«${a.urdu}»\n'
        '— ${a.reference}\n\n'
        '📲 نورِ قرآن ایپ ڈاؤن لوڈ کریں:\n'
        '${ShareService.kPlayStoreUrl}';
  }

  Future<Uint8List?> _captureCardPng() async {
    try {
      final boundary = _repaintKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: 2.5);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  Future<void> _onShareWhatsApp() async {
    if (_capturing) return;
    setState(() => _capturing = true);
    HapticFeedback.lightImpact();
    try {
      final png = await _captureCardPng();
      await ShareService.shareCardOnWhatsApp(
        pngBytes: png,
        captionText: _buildWhatsAppMessage(),
        fileName:
            'noor_e_quran_ayat_${widget.dailyAyah.surahNumber}_${widget.dailyAyah.ayahNumber}.png',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('آیت کارڈ تصویر اور ایپ لنک واٹس ایپ پر شیئر کے لیے تیار ہے!'),
            backgroundColor: Color(0xFF15803D),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final accent = widget.accent;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: RepaintBoundary(
        key: _repaintKey,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: isDark
                    ? [const Color(0xFF102823), const Color(0xFF081915)]
                    : [const Color(0xFFFFFDF8), const Color(0xFFF9F2E1)],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppColors.gold.withValues(alpha: isDark ? 0.55 : 0.72),
                width: 1.3,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: isDark ? 0.12 : 0.16),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Subtle Quilted Diamond Lattice + Horizontal Gold Ribbon Band + Rotating Mandala
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _mandalaCtrl,
                    builder: (context, _) {
                      return CustomPaint(
                        painter: _RotatingMandalaRibbonPainter(
                          angle: _mandalaCtrl.value * 2 * math.pi,
                          accent: accent,
                          isDark: isDark,
                        ),
                      );
                    },
                  ),
                ),

                // Foreground Content (Clean, Crisp, Compact)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Compact Header Row
                      Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            size: 15,
                            color: AppColors.gold,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              'آج کی منتخب آیت',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w900,
                                color: isDark ? AppColors.goldLight : accent,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: isDark ? 0.28 : 0.10),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.gold.withValues(alpha: 0.45),
                                width: 0.7,
                              ),
                            ),
                            child: Text(
                              widget.dailyAyah.reference,
                              style: TextStyle(
                                fontSize: 10.5,
                                color: isDark ? AppColors.goldLight : accent,
                                fontWeight: FontWeight.w800,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Arabic Ayah
                      Text(
                        widget.dailyAyah.arabic,
                        textAlign: TextAlign.center,
                        style: AppTheme.arabicStyle(
                          fontSize: 24.5,
                          color: isDark ? Colors.white : AppColors.mushafInk,
                          fontWeight: FontWeight.w700,
                          height: 1.7,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Urdu Translation
                      Text(
                        widget.dailyAyah.urdu,
                        textAlign: TextAlign.center,
                        style: AppTheme.urduStyle(
                          fontSize: 14,
                          color: cs.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Compact Action Row: Small "قرآن میں کھولیں" + Small Circular WhatsApp Icon + Subtle Download Link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Small Open in Quran Pill
                          Material(
                            color: accent,
                            borderRadius: BorderRadius.circular(20),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: widget.onOpenInQuran,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 6.5,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.menu_book_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'قرآن میں کھولیں',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Small Circular WhatsApp Icon Button (direct full card + link share)
                          Tooltip(
                            message: 'پورا کارڈ واٹس ایپ پر شیئر کریں',
                            child: Material(
                              color: const Color(0xFF25D366),
                              shape: const CircleBorder(),
                              elevation: 2,
                              shadowColor: const Color(0xFF25D366)
                                  .withValues(alpha: 0.4),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: _capturing ? null : _onShareWhatsApp,
                                child: SizedBox(
                                  width: 34,
                                  height: 34,
                                  child: Center(
                                    child: _capturing
                                        ? const SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : CustomPaint(
                                            size: const Size(18, 18),
                                            painter: _WhatsAppGlyphPainter(),
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Tiny Subtle Clickable App Download Link
                      Center(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => ShareService.openPlayStore(),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            child: Text(
                              '📲 نورِ قرآن ایپ ڈاؤن لوڈ کریں ↗',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.goldSoft
                                    : const Color(0xFF8A6820),
                                decoration: TextDecoration.underline,
                                decorationColor:
                                    AppColors.gold.withValues(alpha: 0.7),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Rotating Ornate Golden Islamic Mandala + Subtle Diamond Lattice + Gold Ribbon Lines
class _RotatingMandalaRibbonPainter extends CustomPainter {
  final double angle;
  final Color accent;
  final bool isDark;

  _RotatingMandalaRibbonPainter({
    required this.angle,
    required this.accent,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Subtle diamond lattice background texture (like the Pinterest reference, in light warm gold)
    final latticePaint = Paint()
      ..color = AppColors.gold.withValues(alpha: isDark ? 0.05 : 0.07)
      ..strokeWidth = 0.7;
    const step = 28.0;
    for (double x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        latticePaint,
      );
      canvas.drawLine(
        Offset(x + size.height, 0),
        Offset(x, size.height),
        latticePaint,
      );
    }

    // 2. Soft horizontal golden-lined ribbon band across the middle
    final bandTop = size.height * 0.19;
    final bandBottom = size.height * 0.81;
    final bandRect = Rect.fromLTRB(0, bandTop, size.width, bandBottom);
    canvas.drawRect(
      bandRect,
      Paint()
        ..color = isDark
            ? const Color(0xFF0D2620).withValues(alpha: 0.55)
            : const Color(0xFFFFFDF7).withValues(alpha: 0.72),
    );

    final ribbonLinePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          AppColors.gold.withValues(alpha: 0.15),
          AppColors.gold.withValues(alpha: 0.78),
          const Color(0xFFFFF3C4),
          AppColors.gold.withValues(alpha: 0.78),
          AppColors.gold.withValues(alpha: 0.15),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, 2))
      ..strokeWidth = 1.4;
    canvas.drawLine(
      Offset(0, bandTop),
      Offset(size.width, bandTop),
      ribbonLinePaint,
    );
    canvas.drawLine(
      Offset(0, bandBottom),
      Offset(size.width, bandBottom),
      ribbonLinePaint,
    );

    // 3. Continuously Rotating Ornate Golden Mandala Rosette (positioned delicately on the left edge)
    final mandalaCenter = Offset(size.width * 0.14, size.height * 0.50);
    final outerR = math.min(size.height * 0.44, 86.0);

    canvas.save();
    canvas.translate(mandalaCenter.dx, mandalaCenter.dy);
    canvas.rotate(angle);

    final goldStroke = Paint()
      ..color = AppColors.gold.withValues(alpha: isDark ? 0.34 : 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05;
    final goldFill = Paint()
      ..color = AppColors.gold.withValues(alpha: isDark ? 0.09 : 0.12);
    final accentFill = Paint()
      ..color = accent.withValues(alpha: isDark ? 0.12 : 0.055);

    // Outer 12-point star petals
    const petals = 12;
    for (int i = 0; i < petals; i++) {
      final a = (i * 2 * math.pi) / petals;
      canvas.save();
      canvas.rotate(a);

      // Pointed lotus/mandala outer arch
      final outerPetal = Path()
        ..moveTo(0, -outerR)
        ..quadraticBezierTo(outerR * 0.22, -outerR * 0.62, outerR * 0.14, -outerR * 0.38)
        ..lineTo(-outerR * 0.14, -outerR * 0.38)
        ..quadraticBezierTo(-outerR * 0.22, -outerR * 0.62, 0, -outerR)
        ..close();
      canvas.drawPath(outerPetal, goldFill);
      canvas.drawPath(outerPetal, goldStroke);

      // Inner filigree teardrop petal
      final innerPetal = Path()
        ..moveTo(0, -outerR * 0.66)
        ..quadraticBezierTo(outerR * 0.13, -outerR * 0.46, 0, -outerR * 0.26)
        ..quadraticBezierTo(-outerR * 0.13, -outerR * 0.46, 0, -outerR * 0.66)
        ..close();
      canvas.drawPath(innerPetal, accentFill);
      canvas.drawPath(innerPetal, goldStroke);

      canvas.restore();
    }

    // Concentric delicate golden mandala rings
    canvas.drawCircle(Offset.zero, outerR * 0.68, goldStroke);
    canvas.drawCircle(Offset.zero, outerR * 0.40, goldStroke);
    canvas.drawCircle(Offset.zero, outerR * 0.20, goldFill);
    canvas.drawCircle(Offset.zero, outerR * 0.20, goldStroke);

    canvas.restore();

    // Counter-rotating subtle smaller mirror mandala accent on top-right
    final mirrorCenter = Offset(size.width * 0.92, size.height * 0.18);
    canvas.save();
    canvas.translate(mirrorCenter.dx, mirrorCenter.dy);
    canvas.rotate(-angle * 0.8);
    final smallR = 26.0;
    for (int i = 0; i < 8; i++) {
      canvas.save();
      canvas.rotate(i * math.pi / 4);
      final p = Path()
        ..moveTo(0, -smallR)
        ..quadraticBezierTo(smallR * 0.24, -smallR * 0.5, 0, -smallR * 0.22)
        ..quadraticBezierTo(-smallR * 0.24, -smallR * 0.5, 0, -smallR)
        ..close();
      canvas.drawPath(p, goldFill);
      canvas.drawPath(p, goldStroke);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RotatingMandalaRibbonPainter oldDelegate) =>
      oldDelegate.angle != angle ||
      oldDelegate.accent != accent ||
      oldDelegate.isDark != isDark;
}

/// Crisp White WhatsApp Speech-Bubble + Phone Glyph Painter
class _WhatsAppGlyphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Speech bubble circle with bottom-left tail
    final center = Offset(w * 0.52, h * 0.47);
    final r = w * 0.41;
    final bubble = Path()
      ..addArc(
        Rect.fromCircle(center: center, radius: r),
        2.65,
        2 * math.pi - 0.65,
      )
      ..lineTo(w * 0.08, h * 0.92)
      ..close();
    canvas.drawPath(bubble, stroke);

    // Inner phone receiver curve
    final phone = Path()
      ..moveTo(w * 0.38, h * 0.34)
      ..quadraticBezierTo(w * 0.41, h * 0.56, w * 0.66, h * 0.60);
    canvas.drawPath(
      phone,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// "Share App & Earn Sawab (صدقہ جاریہ)" Card — opened from the "ایپ شیئر کریں" tile in MoreHubScreen
class ShareAppSawabCard extends StatelessWidget {
  final Color accent;

  const ShareAppSawabCard({super.key, required this.accent});

  static const String _shareInviteText =
      '🌙 *نورِ قرآن (Noor-e-Quran) — مکمل اسلامی ایپ*\n\n'
      'قرآن مجید (تجوید اور اردو ترجمہ)، دل کی تسبیح کاؤنٹر، اذان الرٹس، قبلہ رخ کمپاس، ۴۰ احادیث اور ۱۰۰ مسنون دعائیں!\n\n'
      'صدقہ جاریہ کی نیت سے آگے شیئر کریں اور ثواب کمائیں 🤲\n'
      '📲 ڈاؤن لوڈ لنک:\n'
      '${ShareService.kPlayStoreUrl}';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentDark = AppTheme.darken(accent, 0.18);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: isDark
                ? [const Color(0xFF0E2C25), const Color(0xFF081D18)]
                : [accent, accentDark],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: AppColors.gold.withValues(alpha: 0.65),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.24),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.6),
                    ),
                  ),
                  child: const Icon(
                    Icons.volunteer_activism_rounded,
                    color: AppColors.goldLight,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ایپ شیئر کریں اور ثواب کمائیں',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w900,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 2),
                      Text(
                        'صدقہ جاریہ • نیکی پھیلانے پر برابر ثواب ملتا ہے',
                        style: TextStyle(
                          color: AppColors.goldSoft,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Short Clickable Play Store Link Pill
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => ShareService.openPlayStore(),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.4),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.link_rounded,
                      size: 16,
                      color: AppColors.goldLight,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        ShareService.kShortPlayStoreLabel,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.goldLight,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(
                      Icons.open_in_new_rounded,
                      size: 14,
                      color: AppColors.goldLight,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // WhatsApp Share + Copy Link Buttons
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF16A34A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    onPressed: () =>
                        ShareService.shareTextOnWhatsApp(_shareInviteText),
                    icon: const Icon(Icons.share_rounded, size: 17),
                    label: const Text(
                      'واٹس ایپ شیئر',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.goldLight,
                    side: BorderSide(
                      color: AppColors.gold.withValues(alpha: 0.75),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  onPressed: () {
                    Clipboard.setData(
                      const ClipboardData(text: _shareInviteText),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('ایپ کا لنک کاپی ہو گیا! اب دوستوں کے ساتھ شیئر کریں'),
                        backgroundColor: Color(0xFF0F766E),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text(
                    'لنک کاپی',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
