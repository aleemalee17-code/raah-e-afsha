// ============================================================
//  Lesson Complete Screen — سبق مکمل 🎉
//
//  کوئز مکمل ہونے کے بعد خودبخود آتی ہے (completion flow)
//
//  initState میں:
//   • ProgressService.markLessonCompleted(lessonId) کہا جاتا ہے
//   • ستارے پڑھے جاتے ہیں
//
//  bilingual: titleEn — انگریزی موڈ میں عنوان
//  LanguageListener: زبان بدلنے پر خودبخود rebuild
// ============================================================

import 'package:flutter/material.dart';
import 'app_strings.dart';
import 'app_theme.dart';
import 'language_service.dart';
import 'progress_service.dart';
import 'widgets/language_toggle_button.dart';

class LessonCompleteScreen extends StatefulWidget {
  final String lessonId;    // سبق ID — completion محفوظ کرنے کے لیے
  final String lessonCode;  // "قاعدہ-01"
  final String title;       // سبق کا اردو عنوان
  final String titleEn;     // سبق کا انگریزی عنوان (اختیاری)
  final Color  accentColor;
  final int    quizScore;   // کوئز کے صحیح جوابات
  final int    quizTotal;   // کوئز کے کل سوالات

  const LessonCompleteScreen({
    super.key,
    required this.lessonId,
    required this.lessonCode,
    required this.title,
    required this.accentColor,
    required this.quizScore,
    required this.quizTotal,
    this.titleEn = '',
  });

  @override
  State<LessonCompleteScreen> createState() =>
      _LessonCompleteScreenState();
}

class _LessonCompleteScreenState extends State<LessonCompleteScreen>
    with SingleTickerProviderStateMixin, LanguageListener<LessonCompleteScreen> {

  late final AnimationController _ctrl;

  // emoji bounce: 0.0–0.65
  late final Animation<double> _emojiScale;

  // باقی مواد: 0.35–1.0 — fade + subtle slide up
  late final Animation<double> _contentFade;
  late final Animation<Offset>  _contentSlide;

  int _earnedStars = 0;

  // زبان کے مطابق سبق عنوان
  String get _displayTitle {
    if (!AppStrings.isUrdu && widget.titleEn.isNotEmpty) {
      return widget.titleEn;
    }
    return widget.title;
  }

  @override
  void initState() {
    super.initState(); // LanguageListener.initState + SingleTickerProvider

    // سبق مکمل محفوظ کریں — fire-and-forget
    ProgressService.instance.markLessonCompleted(widget.lessonId);

    _earnedStars =
        ProgressService.instance.getStarCount(widget.lessonId);

    // ── animation setup ────────────────────────────────────
    _ctrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 680),
    );

    _emojiScale = TweenSequence<double>([
      TweenSequenceItem(
        tween:  Tween(begin: 0.0, end: 1.12)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 65,
      ),
      TweenSequenceItem(
        tween:  Tween(begin: 1.12, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 35,
      ),
    ]).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.65)),
    );

    _contentFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve:  const Interval(0.32, 1.0, curve: Curves.easeOut),
      ),
    );
    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end:   Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve:  const Interval(0.32, 1.0, curve: Curves.easeOut),
      ),
    );

    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose(); // LanguageListener.dispose
  }

  // ──────────────────────────────────────────────────────────
  // اسباق کی فہرست پر واپس
  //  اسٹیک: LessonsScreen → LessonDetailScreen → یہ
  //  دو pop → LessonsScreen
  // ──────────────────────────────────────────────────────────
  void _goToLessonsList() {
    Navigator.of(context).pop();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final int    total   = widget.quizTotal;
    final int    score   = widget.quizScore;
    final bool   perfect = total > 0 && score == total;

    // اسکور کے مطابق پیغام — زبان کے مطابق AppStrings.t سے
    final String message;
    if (perfect) {
      message = AppStrings.t('perfect_msg');
    } else if (total > 0 && score >= (total * 0.6).ceil()) {
      message = AppStrings.t('good_msg');
    } else {
      message = AppStrings.t('try_msg');
    }

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: _appBar(),
      body: SafeArea(
        top:   false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                // ── 🎉 bounce animation ───────────────────────
                ScaleTransition(
                  scale: _emojiScale,
                  child: const Text(
                    '🎉',
                    style: TextStyle(fontSize: 84),
                  ),
                ),
                const SizedBox(height: 22),

                // ── باقی مواد — fade + slide ──────────────────
                FadeTransition(
                  opacity: _contentFade,
                  child: SlideTransition(
                    position: _contentSlide,
                    child: Column(
                      children: [

                        // "سبق مکمل!" heading
                        Text(
                          AppStrings.t('lesson_complete'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color:      AppTheme.textDark,
                            fontSize:   30,
                            fontWeight: FontWeight.w900,
                            height:     1.2,
                          ),
                        ),
                        const SizedBox(height: 6),

                        // سبق عنوان — زبان کے مطابق سمت
                        Directionality(
                          textDirection: AppStrings.isUrdu
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          child: Text(
                            _displayTitle,
                            textAlign: TextAlign.center,
                            style: AppStrings.uiStyle(
                              fontSize:   16,
                              fontWeight: FontWeight.w500,
                              color:      AppTheme.textMuted,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // ── اسکور + ستارے کارڈ ─────────────────
                        _scoreCard(score, total),
                        const SizedBox(height: 22),

                        // ── مبارکباد پیغام ─────────────────────
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: AppStrings.uiStyle(
                            fontSize:   16,
                            fontWeight: FontWeight.w600,
                            color:      AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 36),

                        // ── "اسباق کی فہرست" بٹن ───────────────
                        _CompletionButton(
                          label:  AppStrings.t('lessons_list'),
                          icon:   Icons.list_rounded,
                          filled: true,
                          color:  widget.accentColor,
                          onTap:  _goToLessonsList,
                        ),

                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // AppBar — زبان بٹن + واپس نہیں (فہرست بٹن سے واپس)
  // ──────────────────────────────────────────────────────────
  PreferredSizeWidget _appBar() {
    return AppBar(
      backgroundColor:           AppTheme.bg,
      elevation:                 0,
      surfaceTintColor:          Colors.transparent,
      toolbarHeight:             68,
      automaticallyImplyLeading: false,
      centerTitle:               true,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.lessonCode,
              style: AppTheme.label.copyWith(fontSize: 14)),
          const SizedBox(height: 2),
          Text(
            AppStrings.t('lesson_complete_appbar'),
            style: AppStrings.uiStyle(
              fontSize:   20,
              fontWeight: FontWeight.w700,
              color:      AppTheme.textDark,
              height:     1.2,
            ),
          ),
        ],
      ),
      // زبان بٹن
      actions: const [
        Padding(
          padding: EdgeInsets.only(right: 12),
          child:   LanguageToggleButton(),
        ),
      ],
      // سبز لکیر — سبق مکمل
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(2),
        child: Container(
          height: 2,
          color:  AppTheme.success.withValues(alpha: 0.45),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // اسکور + ستارے کارڈ
  // ──────────────────────────────────────────────────────────
  Widget _scoreCard(int score, int total) {
    return Container(
      width:   double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
      decoration: BoxDecoration(
        color:        AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(
          color: widget.accentColor.withValues(alpha: 0.22),
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color:      Color(0x0D000000),
            blurRadius: 12,
            offset:     Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [

          // کوئز اسکور
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.quiz_rounded,
                  color: AppTheme.textMuted, size: 18),
              const SizedBox(width: 8),
              Text(AppStrings.t('quiz_score_label'), style: AppTheme.label),
              const SizedBox(width: 8),
              Text(
                total > 0 ? '$score / $total' : '–',
                style: TextStyle(
                  color:      widget.accentColor,
                  fontSize:   24,
                  fontWeight: FontWeight.w800,
                  height:     1.0,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFEEEEF5)),
          const SizedBox(height: 14),

          // کمائے ستارے
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.star_rounded,
                  color: Color(0xFFF59E0B), size: 22),
              const SizedBox(width: 6),
              Text(
                '$_earnedStars ${AppStrings.t('stars_earned')}',
                style: const TextStyle(
                  color:      Color(0xFFF59E0B),
                  fontSize:   19,
                  fontWeight: FontWeight.w700,
                  height:     1.1,
                ),
              ),
            ],
          ),

        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// _CompletionButton — solid action بٹن
// ─────────────────────────────────────────────────────────────
class _CompletionButton extends StatelessWidget {
  final String       label;
  final IconData     icon;
  final bool         filled;
  final Color        color;
  final VoidCallback onTap;

  const _CompletionButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width:   double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: filled ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: filled
                ? Colors.transparent
                : color.withValues(alpha: 0.50),
            width: 1.5,
          ),
          boxShadow: filled
              ? [
                  BoxShadow(
                    color:      color.withValues(alpha: 0.26),
                    blurRadius: 12,
                    offset:     const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: filled ? Colors.white : color, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color:      filled ? Colors.white : color,
                fontSize:   15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
