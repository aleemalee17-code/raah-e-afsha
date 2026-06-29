// ============================================================
//  Takhti Screen — تختی / Board
//  سبق کے تمام تختی حروف ایک ساتھ گرڈ میں — اصلی قاعدہ کی طرح
//  ہر خانے میں سیاہ عربی حرف + Amiri خط میں عربی نام (مفرد حروف)
//
//  bilingual: title/titleEn — زبان کے مطابق عنوان
//  عربی حروف ہمیشہ Amiri + RTL (زبان سے قطع نظر)
//  LanguageListener: زبان بدلنے پر خودبخود rebuild
// ============================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Amiri عربی خط
import 'app_strings.dart';
import 'app_theme.dart';
import 'language_service.dart';
import 'letter_data.dart'; // LetterData
import 'widgets/language_toggle_button.dart';

class TakhtiScreen extends StatefulWidget {
  final String           lessonCode;  // "قاعدہ-01"
  final String           title;       // سبق کا اردو عنوان
  final String           titleEn;     // سبق کا انگریزی عنوان (اختیاری)
  final List<LetterData> letters;     // تمام تختی حروف
  final Color            accentColor; // سبق کا لہجہ رنگ

  const TakhtiScreen({
    super.key,
    required this.lessonCode,
    required this.title,
    required this.letters,
    required this.accentColor,
    this.titleEn = '',
  });

  @override
  State<TakhtiScreen> createState() => _TakhtiScreenState();
}

// LanguageListener: زبان بدلنے پر UI تازہ
class _TakhtiScreenState extends State<TakhtiScreen>
    with LanguageListener<TakhtiScreen> {

  // موجودہ زبان کے مطابق عنوان
  String get _displayTitle {
    if (!AppStrings.isUrdu && widget.titleEn.isNotEmpty) {
      return widget.titleEn;
    }
    return widget.title;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar:          _appBar(context),
      body: SafeArea(
        top:   false,
        child: _body(),
      ),
    );
  }

  PreferredSizeWidget _appBar(BuildContext context) {
    return AppBar(
      backgroundColor:  AppTheme.bg,
      elevation:        0,
      surfaceTintColor: Colors.transparent,
      toolbarHeight:    68,

      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: AppTheme.textDark,
          size:  20,
        ),
        onPressed: () => Navigator.pop(context),
      ),

      centerTitle: true,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.lessonCode,
            style: AppTheme.label.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 2),
          Text(
            // 'تختی' یا 'Board' — AppStrings.t سے
            AppStrings.t('takhti_screen'),
            style: AppStrings.uiStyle(
              fontSize:   20,
              fontWeight: FontWeight.w700,
              color:      AppTheme.textDark,
              height:     1.2,
            ),
          ),
        ],
      ),

      // زبان بٹن — AppBar میں
      actions: const [
        Padding(
          padding: EdgeInsets.only(right: 12),
          child:   LanguageToggleButton(),
        ),
      ],

      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(2),
        child: Container(
          height: 2,
          color:  widget.accentColor.withValues(alpha: 0.18),
        ),
      ),
    );
  }

  Widget _body() {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // سبق کا عنوان — زبان کے مطابق سمت
          Directionality(
            textDirection: AppStrings.isUrdu
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: SizedBox(
              width: double.infinity,
              child: Text(
                _displayTitle,
                textAlign: AppStrings.isUrdu
                    ? TextAlign.right
                    : TextAlign.left,
                style: AppStrings.uiStyle(
                  fontSize:   22,
                  fontWeight: FontWeight.w700,
                  color:      AppTheme.textDark,
                  height:     1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),

          // حروف کی تعداد — لہجہ رنگ میں
          Text(
            '${widget.letters.length} ${AppStrings.t('letters_label')}',
            style: TextStyle(
              color:      widget.accentColor,
              fontSize:   12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),

          // تختی گرڈ — عربی ترتیب: پہلا حرف اوپر دائیں
          // Directionality.rtl: index 0 اوپر دائیں، قطار دائیں سے بائیں
          Expanded(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 100,
                  mainAxisSpacing:    10,
                  crossAxisSpacing:   10,
                  childAspectRatio:   1,
                ),
                itemCount:   widget.letters.length,
                itemBuilder: (_, i) => _letterCell(widget.letters[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // ایک حرف کا خانہ
  // اوپر: سیاہ عربی حرف (Amiri، 36px)
  // نیچے: عربی کلاسیکی نام (Amiri، 9px) — صرف مفرد حروف
  // عربی ہمیشہ Amiri + زبان سے قطع نظر RTL
  // ──────────────────────────────────────────────────────────
  Widget _letterCell(LetterData letter) {
    final String? arabicName = kArabicLetterNames[letter.arabic];

    return Container(
      decoration: BoxDecoration(
        color:        AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: widget.accentColor.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color:      Color(0x08000000),
            blurRadius: 4,
            offset:     Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // عربی حرف — ہمیشہ Amiri، ہمیشہ سیاہ
          Text(
            letter.arabic,
            style: GoogleFonts.amiri(
              color:      const Color(0xFF1A1A1A),
              fontSize:   36,
              fontWeight: FontWeight.w700,
              height:     1.1,
            ),
          ),

          // عربی نام — مفرد حروف کے لیے Amiri
          if (arabicName != null) ...[
            const SizedBox(height: 3),
            Text(
              arabicName,
              style: GoogleFonts.amiri(
                color:      AppTheme.textMuted,
                fontSize:   9,
                fontWeight: FontWeight.w400,
                height:     1.0,
              ),
              overflow:  TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              maxLines:  1,
            ),
          ],
        ],
      ),
    );
  }
}
