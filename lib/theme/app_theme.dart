import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ThemeColorPreset {
  final String id;
  final String nameUr;
  final Color color;

  const ThemeColorPreset({
    required this.id,
    required this.nameUr,
    required this.color,
  });
}

/// Curated luxury Islamic color presets (user can also craft ANY custom color in Settings)
const List<ThemeColorPreset> kThemeColorPresets = [
  ThemeColorPreset(id: 'emerald', nameUr: 'شاہی زمرد', color: Color(0xFF0B6E4F)),
  ThemeColorPreset(id: 'sapphire', nameUr: 'مدینہ نیلا', color: Color(0xFF1D4ED8)),
  ThemeColorPreset(id: 'haram_teal', nameUr: 'فیروزی حرم', color: Color(0xFF0F766E)),
  ThemeColorPreset(id: 'burgundy', nameUr: 'شاہی عنابی', color: Color(0xFF881337)),
  ThemeColorPreset(id: 'andalus', nameUr: 'اندلسی جامنی', color: Color(0xFF6D28D9)),
  ThemeColorPreset(id: 'forest', nameUr: 'گنبدِ خضرا', color: Color(0xFF15803D)),
  ThemeColorPreset(id: 'bronze', nameUr: 'سنہری کانسی', color: Color(0xFFB45309)),
  ThemeColorPreset(id: 'midnight', nameUr: 'شاہی سلیٹ', color: Color(0xFF1E293B)),
];

class AppColors {
  // Luxury Royal Emerald & Champagne Gold default anchors (zero harsh neon!)
  static const limeShine = Color(0xFFD4AF37); // Warm Royal Gold highlight
  static const emeraldDeep = Color(0xFF0B6E4F); // Rich Islamic Royal Emerald
  static const emeraldMid = Color(0xFF138A63); // Soft jewel emerald
  static const emeraldLight = Color(0xFF34D399); // Crisp mint highlight
  static const emeraldDarkAccent = Color(0xFF064E3B);
  static const gold = Color(0xFFD4AF37);
  static const goldLight = Color(0xFFFDE68A);
  static const goldSoft = Color(0xFFFEF9E7);

  // Luxury Mushaf Paper tones
  static const mushafPaper = Color(0xFFFDF8EC);
  static const mushafBorder = Color(0xFFD9C38C);
  static const mushafInk = Color(0xFF121212);

  // Light Mode (Ultra-clean crisp ivory-white canvas)
  static const lightBg = Color(0xFFF6F8F7);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFE2E8F0);

  // Dark Mode (Deep obsidian velvet)
  static const darkBg = Color(0xFF0A1210);
  static const darkCard = Color(0xFF13201C);
  static const darkBorder = Color(0xFF233831);

  // Sepia Mode (Warm classical manuscript paper)
  static const sepiaBg = Color(0xFFF7EFE0);
  static const sepiaCard = Color(0xFFFFFBF2);
  static const sepiaBorder = Color(0xFFE2CFAF);
  static const sepiaText = Color(0xFF23190E);
}

enum AppThemeMode { light, dark, sepia }

class AppTheme {
  static Color darken(Color c, [double amount = 0.14]) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.08, 0.92)).toColor();
  }

  static Color lighten(Color c, [double amount = 0.14]) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.12, 0.96)).toColor();
  }

  static ThemeData build(AppThemeMode mode, {int accentColorValue = 0xFF0B6E4F}) {
    final bool isDark = mode == AppThemeMode.dark;
    final bool isSepia = mode == AppThemeMode.sepia;
    final Color accent = Color(accentColorValue);
    final Color accentDark = darken(accent, 0.12);
    final Color accentSoftTint = Color.alphaBlend(
      accent.withValues(alpha: 0.045),
      const Color(0xFFF9FAFB),
    );

    final Color scaffoldBg = isDark
        ? AppColors.darkBg
        : isSepia
            ? AppColors.sepiaBg
            : accentSoftTint;

    final Color cardBg = isDark
        ? AppColors.darkCard
        : isSepia
            ? AppColors.sepiaCard
            : AppColors.lightCard;

    final Color borderColor = isDark
        ? Color.alphaBlend(accent.withValues(alpha: 0.28), AppColors.darkBorder)
        : isSepia
            ? AppColors.sepiaBorder
            : Color.alphaBlend(accent.withValues(alpha: 0.16), const Color(0xFFE5E7EB));

    // Crisp, razor-sharp typography (NEVER dull!)
    final Color primaryText = isDark
        ? const Color(0xFFF8FAFC)
        : isSepia
            ? AppColors.sepiaText
            : const Color(0xFF0F172A);

    final Color secondaryText = isDark
        ? const Color(0xFFCBD5E1)
        : isSepia
            ? const Color(0xFF57442E)
            : const Color(0xFF334155);

    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme(
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    ).apply(
      bodyColor: primaryText,
      displayColor: primaryText,
    );

    final Color schemePrimary = isDark ? lighten(accent, 0.22) : accent;

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: scaffoldBg,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: schemePrimary,
        onPrimary: isDark ? const Color(0xFF071510) : Colors.white,
        primaryContainer: accent.withValues(alpha: isDark ? 0.28 : 0.12),
        onPrimaryContainer: isDark ? Colors.white : accentDark,
        secondary: AppColors.gold,
        onSecondary: const Color(0xFF1F1600),
        error: const Color(0xFFDC2626),
        onError: Colors.white,
        surface: cardBg,
        onSurface: primaryText,
        outline: borderColor,
        onSurfaceVariant: secondaryText,
      ),
      textTheme: baseTextTheme,
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: isDark ? 0 : 1.5,
        shadowColor: accent.withValues(alpha: 0.10),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: borderColor, width: 1.0),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? AppColors.darkCard : accent,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: borderColor.withValues(alpha: 0.75),
        thickness: 1,
        space: 1,
      ),
    );
  }

  static TextStyle arabicStyle({
    double fontSize = 26,
    Color? color,
    FontWeight fontWeight = FontWeight.w500,
    double height = 2.0,
    String fontFamily = 'amiri',
  }) {
    switch (fontFamily) {
      case 'scheherazade':
        return GoogleFonts.scheherazadeNew(
          fontSize: fontSize,
          color: color,
          fontWeight: fontWeight,
          height: height,
        );
      case 'naskh':
        return GoogleFonts.notoNaskhArabic(
          fontSize: fontSize,
          color: color,
          fontWeight: fontWeight,
          height: height,
        );
      case 'lateef':
        return GoogleFonts.lateef(
          fontSize: fontSize + 3,
          color: color,
          fontWeight: fontWeight,
          height: height * 0.9,
        );
      case 'amiriQuran':
        return GoogleFonts.amiriQuran(
          fontSize: fontSize,
          color: color,
          fontWeight: fontWeight,
          height: height,
        );
      default:
        return GoogleFonts.amiri(
          fontSize: fontSize,
          color: color,
          fontWeight: fontWeight,
          height: height,
        );
    }
  }

  static TextStyle urduStyle({
    double fontSize = 15,
    Color? color,
    FontWeight fontWeight = FontWeight.w500,
    double height = 1.9,
  }) {
    return GoogleFonts.notoNastaliqUrdu(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      height: height,
    );
  }
}
