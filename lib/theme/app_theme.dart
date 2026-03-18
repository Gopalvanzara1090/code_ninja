import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Brand Colors ───────────────────────────────────────────────────────
  static const Color saffron = Color(0xFFFF9933);
  static const Color saffronLight = Color(0xFFFFBD66);
  static const Color saffronGlow = Color(0xFFFFAA44);
  static const Color indigo = Color(0xFF4B0082);
  static const Color indigoLight = Color(0xFF7B2FBE);
  static const Color indigoNeon = Color(0xFF9D4EDD);
  static const Color teal = Color(0xFF008080);
  static const Color tealLight = Color(0xFF00B3B3);
  static const Color tealGlow = Color(0xFF00E5CC);

  // ── Surface Colors ────────────────────────────────────────────────────
  static const Color darkBg = Color(0xFF0A0A1A);
  static const Color darkBg2 = Color(0xFF0D0D2B);
  static const Color cardDark = Color(0xFF141432);
  static const Color cardDark2 = Color(0xFF1A1A3E);
  static const Color glassBg = Color(0x1AFFFFFF); // 10% white
  static const Color glassBorder = Color(0x33FFFFFF); // 20% white
  static const Color cream = Color(0xFFFFF8F0);
  static const Color cardLight = Color(0xFFFFFFFF);

  // ── Semantic Colors ───────────────────────────────────────────────────
  static const Color errorRed = Color(0xFFE53935);
  static const Color successGreen = Color(0xFF43A047);
  static const Color warningYellow = Color(0xFFFFC107);

  // ── Neon Glow Shadows ─────────────────────────────────────────────────
  static List<BoxShadow> neonShadow(Color color, {double blur = 20, double spread = 2}) => [
    BoxShadow(color: color.withOpacity(0.4), blurRadius: blur, spreadRadius: spread),
    BoxShadow(color: color.withOpacity(0.15), blurRadius: blur * 2, spreadRadius: spread * 2),
  ];

  static BoxDecoration glassMorphism({
    Color? borderColor,
    double borderRadius = 20,
    double opacity = 0.1,
  }) => BoxDecoration(
    color: Colors.white.withOpacity(opacity),
    borderRadius: BorderRadius.circular(borderRadius),
    border: Border.all(color: borderColor ?? glassBorder, width: 1),
  );

  // ── Gradients ─────────────────────────────────────────────────────────
  static const LinearGradient bgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A0A1A), Color(0xFF0D0D2B), Color(0xFF081A1A)],
  );

  static const LinearGradient saffronGradient = LinearGradient(
    colors: [saffron, Color(0xFFFF6B35)],
  );

  static const LinearGradient indigoGradient = LinearGradient(
    colors: [indigo, indigoNeon],
  );

  static const LinearGradient tealGradient = LinearGradient(
    colors: [teal, tealGlow],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0D0D2B), Color(0xFF1A0A3D), Color(0xFF081A1A)],
  );

  // ── Theme Data ────────────────────────────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: saffron,
        brightness: Brightness.dark,
        primary: saffron,
        secondary: indigoNeon,
        tertiary: tealGlow,
        surface: cardDark,
      ),
      scaffoldBackgroundColor: darkBg,
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme).copyWith(
        headlineLarge: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white),
        headlineMedium: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
        titleLarge: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
        titleMedium: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white70),
        bodyLarge: GoogleFonts.nunito(fontSize: 16, color: Colors.white70),
        bodyMedium: GoogleFonts.nunito(fontSize: 14, color: Colors.white54),
        bodySmall: GoogleFonts.nunito(fontSize: 12, color: Colors.white38),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: saffron,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15),
          elevation: 0,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardDark2,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide:const BorderSide(color: glassBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: saffron, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        hintStyle: GoogleFonts.nunito(color: Colors.white24),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: cardDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: saffron,
        primary: saffron,
        secondary: indigo,
        tertiary: teal,
        surface: cardLight,
      ),
      scaffoldBackgroundColor: cream,
      textTheme: GoogleFonts.poppinsTextTheme().copyWith(
        headlineLarge: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w800, color: indigo),
        headlineMedium: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: indigo),
        titleLarge: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: indigo),
        bodyLarge: GoogleFonts.nunito(fontSize: 16, color: Colors.black87),
        bodyMedium: GoogleFonts.nunito(fontSize: 14, color: Colors.black54),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: cream,
        foregroundColor: indigo,
        elevation: 0,
        titleTextStyle: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, color: indigo),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: saffron,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      cardTheme: CardThemeData(
        color: cardLight,
        elevation: 4,
        shadowColor: saffron.withOpacity(0.15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: saffron.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: saffron, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        hintStyle: GoogleFonts.nunito(color: Colors.grey.shade400),
      ),
    );
  }
}
