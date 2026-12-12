import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Rule-based Quranic Tajweed colorizer for Uthmani/Arabic text.
/// Colors:
/// - Madd (elongation ٓ): Crimson (#E11D48)
/// - Ghunnah (نّ / مّ): Emerald (#059669)
/// - Qalqalah (ق ط ب ج د with sukun ْ): Sky Blue (#0284C7)
/// - Ikhfa / Tanween / Noon Sakinah: Amber (#D97706)
class TajweedText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color baseColor;
  final bool enabled;
  final String fontFamily;
  final TextAlign textAlign;

  const TajweedText({
    super.key,
    required this.text,
    required this.fontSize,
    required this.baseColor,
    this.enabled = true,
    this.fontFamily = 'amiri',
    this.textAlign = TextAlign.right,
  });

  static const _maddColor = Color(0xFFE11D48);
  static const _ghunnahColor = Color(0xFF059669);
  static const _qalqalahColor = Color(0xFF0284C7);
  static const _ikhfaColor = Color(0xFFD97706);

  static const _qalqalahLetters = {'ق', 'ط', 'ب', 'ج', 'د'};
  static const _diacritics = {
    '\u064B', '\u064C', '\u064D', '\u064E', '\u064F', '\u0650', '\u0651',
    '\u0652', '\u0653', '\u0654', '\u0655', '\u0670', '\u06DF', '\u06E0',
    '\u06E1', '\u06E2', '\u06E5', '\u06E6',
  };

  List<TextSpan> _buildSpans(TextStyle baseStyle) {
    final spans = <TextSpan>[];
    final chars = text.split('');
    int i = 0;

    while (i < chars.length) {
      final base = chars[i];
      int j = i + 1;
      while (j < chars.length && _diacritics.contains(chars[j])) {
        j++;
      }
      final cluster = chars.sublist(i, j).join();
      Color? ruleColor;

      if (cluster.contains('\u0653') || cluster.contains('\u0670')) {
        // Maddah / Superscript Alif
        ruleColor = _maddColor;
      } else if ((base == 'ن' || base == 'م') && cluster.contains('\u0651')) {
        // Ghunnah (Noon/Meem Mushaddadah)
        ruleColor = _ghunnahColor;
      } else if (_qalqalahLetters.contains(base) &&
          (cluster.contains('\u0652') || cluster.contains('\u06E1'))) {
        // Qalqalah with sukun
        ruleColor = _qalqalahColor;
      } else if (cluster.contains('\u064B') ||
          cluster.contains('\u064C') ||
          cluster.contains('\u064D') ||
          (base == 'ن' &&
              (cluster.contains('\u0652') || cluster.contains('\u06E1')))) {
        // Tanween / Noon Sakinah
        ruleColor = _ikhfaColor;
      }

      spans.add(
        TextSpan(
          text: cluster,
          style: ruleColor != null
              ? baseStyle.copyWith(color: ruleColor)
              : baseStyle,
        ),
      );
      i = j;
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = AppTheme.arabicStyle(
      fontSize: fontSize,
      color: baseColor,
      fontFamily: fontFamily,
    );

    if (!enabled) {
      return Text(
        text,
        textAlign: textAlign,
        textDirection: TextDirection.rtl,
        style: baseStyle,
      );
    }

    return RichText(
      textAlign: textAlign,
      textDirection: TextDirection.rtl,
      text: TextSpan(children: _buildSpans(baseStyle)),
    );
  }
}
