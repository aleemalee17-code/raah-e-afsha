// ============================================================
//  AppTheme — پوری ایپ کا مشترکہ تھیم
//  یہی رنگ، فونٹ اور اشکال ہر اسکرین میں استعمال ہوں گی
// ============================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Amiri — عربی حروف کے لیے

// ─────────────────────────────────────────────────────────────
// نرم fade صفحہ منتقلی — ~220ms، Android اور Windows کے لیے
// iOS پر CupertinoPageTransitionsBuilder (swipe-back کے لیے)
// ─────────────────────────────────────────────────────────────
class _FadePageTransitionsBuilder extends PageTransitionsBuilder {
  const _FadePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
      child: child,
    );
  }
}

class AppTheme {
  AppTheme._(); // کوئی آبجیکٹ نہیں بنانا

  // ─────────────────────────────────────────────────────────
  // رنگ — Colors
  // ─────────────────────────────────────────────────────────

  /// اسکرین کا پس منظر
  static const Color bg          = Color(0xFFF5F4F8);

  /// کارڈ / سطح — سفید
  static const Color surface     = Color(0xFFFFFFFF);

  /// بنفشی لہجہ (primary)
  static const Color purple      = Color(0xFF7C5CD6);

  /// ہلکا بنفشی (gradient دوسرا سرا)
  static const Color purpleLight = Color(0xFF9B7BE0);

  /// گہری تحریر
  static const Color textDark    = Color(0xFF1F2230);

  /// مدھم تحریر
  static const Color textMuted   = Color(0xFF8A8A9A);

  /// کامیابی / مکمل — سبز
  static const Color success     = Color(0xFF34C759);

  /// بند / غیر فعال عناصر — ہلکا سرمئی
  static const Color locked      = Color(0xFFD8D8E0);

  // ─────────────────────────────────────────────────────────
  // مقررہ اعداد — Layout Constants
  // ─────────────────────────────────────────────────────────

  /// کارڈ کے گول کونوں کا رداس
  static const double cardRadius     = 18;

  /// پیڈنگ کا معیاری فاصلہ
  static const double defaultPadding = 16;

  // ─────────────────────────────────────────────────────────
  // خطاطی طریقے — Font Helpers
  // const TextStyle استعمال نہ کریں — Google Fonts runtime پر لوڈ ہوتے ہیں
  // ─────────────────────────────────────────────────────────

  /// عربی حروف — Amiri خطاطی کا خط، بڑا اور واضح
  static TextStyle arabicStyle({
    double fontSize           = 32,
    Color? color,
    FontWeight fontWeight     = FontWeight.w700,
    double height             = 1.2,
  }) =>
      GoogleFonts.amiri(
        fontSize:   fontSize,
        color:      color ?? textDark,
        fontWeight: fontWeight,
        height:     height,
      );

  /// اردو UI متن — Noto Nastaliq Urdu (Google Fonts)
  // بچوں اور بڑوں کے لیے سب سے صاف اور خوانا نستعلیق خط
  // height 2.0 ڈیفالٹ — نستعلیق کے بلند حروف کو سانس لینے کی جگہ
  static TextStyle urduStyle({
    double fontSize           = 15,
    Color? color,
    FontWeight fontWeight     = FontWeight.w400,
    double height             = 2.0,
  }) =>
      GoogleFonts.notoNastaliqUrdu(
        fontSize:   fontSize,
        color:      color ?? textDark,
        fontWeight: fontWeight,
        height:     height,
      );

  // ─────────────────────────────────────────────────────────
  // متنی اشکال — Text Styles
  // (تمام اسکرینوں میں یہی استعمال کریں)
  // ─────────────────────────────────────────────────────────

  /// بڑی سرخی — 22 w700
  static const TextStyle heading = TextStyle(
    color: textDark,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );

  /// ذیلی سرخی — 18 w600
  static const TextStyle subheading = TextStyle(
    color: textDark,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  /// عام متن — 15 w400
  static const TextStyle body = TextStyle(
    color: textDark,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  /// لیبل / کیپشن — 13 مدھم
  static const TextStyle label = TextStyle(
    color: textMuted,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.3,
  );

  // ── ذیلی اشکال — AppBar اور خاص استعمال ──────────────────

  /// AppBar عنوان — 17 w700
  static const TextStyle screenTitle = TextStyle(
    color: textDark,
    fontSize: 17,
    fontWeight: FontWeight.w700,
  );

  /// سلام کی سطر — 17 w700
  static const TextStyle greeting = TextStyle(
    color: textDark,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  /// تاریخ کی سطر — 12 مدھم
  static const TextStyle dateText = TextStyle(
    color: textMuted,
    fontSize: 12,
  );

  /// بنفشی متن بڑا — 14 w700
  static const TextStyle accentLarge = TextStyle(
    color: purple,
    fontSize: 14,
    fontWeight: FontWeight.w700,
  );

  /// بنفشی متن درمیانی — 12 w700
  static const TextStyle accentMedium = TextStyle(
    color: purple,
    fontSize: 12,
    fontWeight: FontWeight.w700,
  );

  /// بنفشی متن چھوٹا — 11 w600
  static const TextStyle accentSmall = TextStyle(
    color: purple,
    fontSize: 11,
    fontWeight: FontWeight.w600,
  );

  /// بیج کا لیبل (LESSON) — 7 w600
  static const TextStyle labelTiny = TextStyle(
    color: textMuted,
    fontSize: 7,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.8,
  );

  // ─────────────────────────────────────────────────────────
  // کارڈ سجاوٹ — Card Decoration
  // ─────────────────────────────────────────────────────────

  /// معیاری سفید کارڈ — گول کونے cardRadius، ہلکا سایہ
  static BoxDecoration cardDecoration({double? radius}) => BoxDecoration(
    color: surface,
    borderRadius: BorderRadius.circular(radius ?? cardRadius),
    boxShadow: const [
      BoxShadow(
        color:      Color(0x0D000000), // ~5% سیاہ سایہ
        blurRadius: 14,
        offset:     Offset(0, 4),
      ),
    ],
  );

  // ─────────────────────────────────────────────────────────
  // MaterialApp تھیم
  // ─────────────────────────────────────────────────────────

  /// MaterialApp میں استعمال: theme: AppTheme.themeData
  static ThemeData get themeData => ThemeData(
    scaffoldBackgroundColor: bg,
    // Noto Nastaliq Urdu — پوری ایپ میں اردو متن کے لیے Google Fonts
    fontFamily: GoogleFonts.notoNastaliqUrdu().fontFamily,
    colorScheme: const ColorScheme.light(
      primary: purple,
      surface: surface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: bg,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      titleTextStyle: screenTitle,
      iconTheme: IconThemeData(color: textDark, size: 20),
    ),
    // نرم fade منتقلی — تمام پلیٹ فارم پر 220ms fade
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: _FadePageTransitionsBuilder(),
        TargetPlatform.iOS:     _FadePageTransitionsBuilder(),
        TargetPlatform.windows: _FadePageTransitionsBuilder(),
      },
    ),
  );
}
