// ============================================================
//  Quiz Screen — کوئز / دہرائی
//
//  سبق کے مفرد حروف (kArabicLetterNames میں موجود) پر مبنی
//  مختصر کوئز — زیادہ سے زیادہ 5 سوال، دو باری باری قسمیں:
//
//   Type A (nameToLetter): نام دکھائیں → صحیح حرف چنیں
//   Type B (letterToName): حرف دکھائیں → صحیح نام چنیں
//
//  ہر سوال: 1 صحیح + 3 غلط آپشن (مخلوط ترتیب)
//  غلط آپشن: پہلے سبق کے حروف سے، پھر عالمی نقشے سے
//
//  Behavior:
//   • ٹیپ → 700ms سبز/سرخ feedback → اگلا سوال
//   • آخر میں نتیجہ: اسکور + پیغام + دوبارہ / واپس
// ============================================================

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Amiri — عربی حروف
import 'app_strings.dart';
import 'app_theme.dart';
import 'language_service.dart';
import 'letter_data.dart';             // LetterData, kArabicLetterNames
import 'lesson_complete_screen.dart';  // LessonCompleteScreen — completion flow
import 'widgets/language_toggle_button.dart';

// ─────────────────────────────────────────────────────────────
// سوال کی قسم — دو میں سے ایک
// ─────────────────────────────────────────────────────────────
enum _QuestionType {
  nameToLetter, // نام دکھائیں → صحیح حرف چنیں
  letterToName, // حرف دکھائیں → صحیح نام چنیں
}

// ─────────────────────────────────────────────────────────────
// ایک سوال کا ڈیٹا ماڈل — immutable
// ─────────────────────────────────────────────────────────────
class _Question {
  final _QuestionType type;
  final String        prompt;      // سوال میں دکھایا جانے والا متن
  final List<String>  options;     // 4 مخلوط آپشن
  final int           answerIndex; // options میں صحیح جواب کا index

  const _Question({
    required this.type,
    required this.prompt,
    required this.options,
    required this.answerIndex,
  });
}

// ─────────────────────────────────────────────────────────────
// QuizScreen — StatefulWidget
// ─────────────────────────────────────────────────────────────
class QuizScreen extends StatefulWidget {
  final String           lessonId;       // سبق ID — completion flow میں ضروری
  final String           lessonCode;
  final String           title;
  final String           titleEn;        // انگریزی عنوان (اختیاری)
  final List<LetterData> letters;        // تختی کے تمام حروف
  final Color            accentColor;
  /// true  = آخری حرف کے بعد خودبخود آیا — کوئز کے بعد سبق مکمل اسکرین کھلے گی
  /// false = AppBar بٹن سے کھلا — نتیجہ اسکرین QuizScreen میں ہی
  final bool             completionMode;

  const QuizScreen({
    super.key,
    required this.lessonId,
    required this.lessonCode,
    required this.title,
    required this.letters,
    required this.accentColor,
    this.titleEn        = '',
    this.completionMode = false,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

// LanguageListener: زبان بدلنے پر UI تازہ
class _QuizScreenState extends State<QuizScreen>
    with SingleTickerProviderStateMixin, LanguageListener<QuizScreen> {

  // ── سوالات و حالت ──────────────────────────────────────────
  late List<_Question> _questions;
  int  _current  = 0;    // موجودہ سوال index
  int  _score    = 0;    // صحیح جوابات کی تعداد
  int? _selected;        // ابھی منتخب آپشن index (null = ابھی نہیں)
  bool _answered = false; // جواب دیا → feedback دکھائیں
  bool _done     = false; // تمام سوال ختم → نتیجہ اسکرین

  // ── سوال ٹرانزیشن animation — fade + subtle slide ──────────
  late final AnimationController _animCtrl;
  late final Animation<double>   _fadeAnim;
  late final Animation<Offset>   _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 220),
    );
    _fadeAnim  = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end:   Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));

    _generateQuestions();
    _animCtrl.forward();

    // edge case: completion mode لیکن کوئی مفرد حرف نہ ملا → براہِ راست completion
    if (widget.completionMode && _questions.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _navigateToComplete();
      });
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  // ──────────────────────────────────────────────────────────
  // سوالات بنانا
  //
  //  1. صرف مفرد حروف (kArabicLetterNames میں موجود) فلٹر کریں
  //  2. مخلوط کریں — ہر بار مختلف ترتیب
  //  3. زیادہ سے زیادہ 5 سوال، باری باری Type A / Type B
  //  4. غلط آپشن: سبق سے، پھر عالمی نقشے سے (ہمیشہ 3 ملتے ہیں)
  // ──────────────────────────────────────────────────────────
  void _generateQuestions() {
    final rng = Random();

    // صرف وہ حروف جن کا نام معلوم ہے
    final valid = widget.letters
        .where((l) => kArabicLetterNames.containsKey(l.arabic))
        .toList();

    if (valid.isEmpty) {
      _questions = [];
      _done      = true; // کوئز ممکن نہیں — فوری نتیجہ
      return;
    }

    // کل سوالات: 5 یا valid.length — جو چھوٹا ہو
    final count  = min(5, valid.length);
    final shuffled = List<LetterData>.from(valid)..shuffle(rng);

    // عالمی fallback pool — غلط آپشن کے لیے (29 حروف)
    final globalEntries = kArabicLetterNames.entries.toList();

    _questions = List.generate(count, (i) {
      // سوال کے لیے حرف — مخلوط فہرست سے، cycle کرتے ہیں
      final correct = shuffled[i % shuffled.length];

      // باری باری A / B — i=0 → A، i=1 → B، i=2 → A ...
      final type = i.isEven
          ? _QuestionType.nameToLetter
          : _QuestionType.letterToName;

      // ── غلط آپشن جمع کریں ────────────────────────────────
      // پہلے سبق کے حروف سے، پھر عالمی نقشے سے پوری کریں
      final wrongPool = <String>{};

      for (final l in valid) {
        if (l.arabic != correct.arabic) wrongPool.add(l.arabic);
      }
      for (final e in globalEntries) {
        if (e.key != correct.arabic) wrongPool.add(e.key);
        if (wrongPool.length >= 20) break; // کافی ہے
      }

      final wrong3 = (wrongPool.toList()..shuffle(rng)).take(3).toList();

      // ── سوال اور آپشن بنائیں ──────────────────────────────
      final String prompt;
      final String correctOpt;
      final List<String> wrongOpts;

      if (type == _QuestionType.nameToLetter) {
        // نام دکھاؤ → حروف میں سے صحیح چنو
        prompt     = kArabicLetterNames[correct.arabic]!;
        correctOpt = correct.arabic;
        wrongOpts  = wrong3; // حروف
      } else {
        // حرف دکھاؤ → ناموں میں سے صحیح چنو
        prompt     = correct.arabic;
        correctOpt = kArabicLetterNames[correct.arabic]!;
        wrongOpts  = wrong3
            .map((a) => kArabicLetterNames[a] ?? a)
            .toList(); // نام
      }

      // آپشن مخلوط کریں — صحیح کا index تلاش کریں
      final opts = [correctOpt, ...wrongOpts]..shuffle(rng);

      return _Question(
        type:        type,
        prompt:      prompt,
        options:     opts,
        answerIndex: opts.indexOf(correctOpt),
      );
    });
  }

  // ──────────────────────────────────────────────────────────
  // آپشن ٹیپ
  // ──────────────────────────────────────────────────────────
  void _onOption(int idx) {
    if (_answered) return; // ایک بار ہی جواب دینا ہے

    final isCorrect = idx == _questions[_current].answerIndex;
    setState(() {
      _selected = idx;
      _answered = true;
      if (isCorrect) _score++;
    });

    // 700ms feedback دکھائیں، پھر اگلا سوال
    Future.delayed(const Duration(milliseconds: 700), _advance);
  }

  // ──────────────────────────────────────────────────────────
  // اگلا سوال یا نتیجہ / سبق مکمل اسکرین
  // ──────────────────────────────────────────────────────────
  void _advance() {
    if (!mounted) return;
    if (_current + 1 >= _questions.length) {
      if (widget.completionMode) {
        // completion flow — QuizScreen کو replace کر کے LessonCompleteScreen کھولیں
        _navigateToComplete();
      } else {
        setState(() => _done = true);
      }
      return;
    }
    _animCtrl.reset();
    setState(() {
      _current++;
      _selected = null;
      _answered = false;
    });
    _animCtrl.forward();
  }

  // ──────────────────────────────────────────────────────────
  // LessonCompleteScreen پر جانا — pushReplacement تاکہ back
  // بٹن QuizScreen پر نہ لوٹائے بلکہ LessonDetailScreen پر
  // ──────────────────────────────────────────────────────────
  void _navigateToComplete() {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => LessonCompleteScreen(
          lessonId:    widget.lessonId,
          lessonCode:  widget.lessonCode,
          title:       widget.title,
          titleEn:     widget.titleEn,
          accentColor: widget.accentColor,
          quizScore:   _score,
          quizTotal:   _questions.length,
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // دوبارہ کوشش — نئے سوال بنائیں
  // ──────────────────────────────────────────────────────────
  void _retry() {
    _animCtrl.reset();
    setState(() {
      _generateQuestions();
      _current  = 0;
      _score    = 0;
      _selected = null;
      _answered = false;
      _done     = false;
    });
    _animCtrl.forward();
  }

  // ──────────────────────────────────────────────────────────
  // build
  // ──────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar:          _appBar(context),
      body: SafeArea(
        top:   false,
        child: _done ? _resultView() : _quizView(),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // AppBar
  // ──────────────────────────────────────────────────────────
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
          Text(widget.lessonCode, style: AppTheme.label.copyWith(fontSize: 14)),
          const SizedBox(height: 2),
          Text(
            AppStrings.t('quiz'),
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
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(2),
        child: Container(
          height: 2,
          color:  widget.accentColor.withValues(alpha: 0.18),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // کوئز کا نظارہ — fade+slide animation کے ساتھ
  // ──────────────────────────────────────────────────────────
  Widget _quizView() {
    // کوئز کے لیے حروف نہیں ملے (مرکب حروف صرف)
    if (_questions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Text(
            AppStrings.t('quiz_no_letters'),
            style: AppTheme.label,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final q = _questions[_current];

    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              // ── ترقی بار + سوال نمبر ──────────────────────
              _progressRow(),
              const SizedBox(height: 24),

              // ── سوال کارڈ ─────────────────────────────────
              _promptCard(q),
              const SizedBox(height: 24),

              // ── 4 آپشن بٹن ────────────────────────────────
              ...List.generate(
                q.options.length,
                (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _optionButton(q, i),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }

  // ── ترقی بار + "سوال X / Y" ─────────────────────────────────
  Widget _progressRow() {
    return Row(
      children: [
        Text(
          '${AppStrings.t('question_label')} ${_current + 1} / ${_questions.length}',
          style: const TextStyle(
            color:      AppTheme.textMuted,
            fontSize:   13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              // ابھی تک صحیح جوابات / کل سوالات
              value:      _current / _questions.length,
              minHeight:  7,
              backgroundColor:
                  widget.accentColor.withValues(alpha: 0.12),
              valueColor:
                  AlwaysStoppedAnimation<Color>(widget.accentColor),
            ),
          ),
        ),
      ],
    );
  }

  // ── سوال کارڈ ───────────────────────────────────────────────
  Widget _promptCard(_Question q) {
    // letterToName → بڑا حرف دکھائیں؛ nameToLetter → عربی نام دکھائیں
    final bool promptIsLetter = q.type == _QuestionType.letterToName;

    return Container(
      width:   double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color:        AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(
          color: widget.accentColor.withValues(alpha: 0.28),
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
          // ہدایت — کیا ڈھونڈنا ہے
          Text(
            promptIsLetter
                ? AppStrings.t('what_is_name')
                : AppStrings.t('which_letter'),
            style: AppStrings.uiStyle(
              fontSize:   13,
              fontWeight: FontWeight.w500,
              color:      AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 16),

          // سوال — حرف (بڑا Amiri) یا نام (درمیانہ Amiri)
          promptIsLetter
              ? Text(
                  q.prompt,
                  style: GoogleFonts.amiri(
                    color:      const Color(0xFF1A1A1A),
                    fontSize:   76,
                    fontWeight: FontWeight.w700,
                    height:     1.0,
                  ),
                )
              : Text(
                  q.prompt,
                  style: GoogleFonts.amiri(
                    color:      const Color(0xFF1A1A1A),
                    fontSize:   36,
                    fontWeight: FontWeight.w700,
                    height:     1.2,
                  ),
                  textAlign: TextAlign.center,
                ),
        ],
      ),
    );
  }

  // ── ایک آپشن بٹن ────────────────────────────────────────────
  //
  //  حالتیں:
  //   • جواب نہیں دیا  → سفید / سرمئی border
  //   • جواب دیا، صحیح → سبز (چاہے ٹیپ کیا ہو یا نہ)
  //   • جواب دیا، غلط ٹیپ → سرخ
  //   • جواب دیا، دوسرے → مدھم
  // ──────────────────────────────────────────────────────────
  Widget _optionButton(_Question q, int idx) {
    final bool isAnswer = idx == q.answerIndex;
    final bool isTapped = _selected == idx;

    // ── رنگ ──────────────────────────────────────────────────
    final Color bgColor;
    final Color borderColor;
    final Color textColor;

    if (!_answered) {
      bgColor     = AppTheme.surface;
      borderColor = AppTheme.locked;
      textColor   = AppTheme.textDark;
    } else if (isAnswer) {
      // ہمیشہ صحیح آپشن کو سبز — صحیح جواب واضح ہو
      bgColor     = AppTheme.success.withValues(alpha: 0.10);
      borderColor = AppTheme.success;
      textColor   = AppTheme.success;
    } else if (isTapped) {
      // غلط ٹیپ — سرخ
      bgColor     = const Color(0xFFFF3B30).withValues(alpha: 0.08);
      borderColor = const Color(0xFFFF3B30);
      textColor   = const Color(0xFFFF3B30);
    } else {
      // دوسرے آپشن — مدھم
      bgColor     = AppTheme.surface;
      borderColor = AppTheme.locked.withValues(alpha: 0.45);
      textColor   = AppTheme.textMuted;
    }

    // ── متن کی شکل — حرف (بڑا) یا نام (درمیانہ) ──────────────
    // nameToLetter → آپشن حروف ہیں → Amiri بڑا
    // letterToName → آپشن نام ہیں  → Amiri درمیانہ
    final bool optsAreLetters = q.type == _QuestionType.nameToLetter;
    final TextStyle optStyle  = optsAreLetters
        ? GoogleFonts.amiri(
            color:      textColor,
            fontSize:   34,
            fontWeight: FontWeight.w700,
            height:     1.1,
          )
        : GoogleFonts.amiri(
            color:      textColor,
            fontSize:   18,
            fontWeight: FontWeight.w600,
            height:     1.2,
          );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve:    Curves.easeOut,
      decoration: BoxDecoration(
        color:        bgColor,
        borderRadius: BorderRadius.circular(14),
        border:       Border.all(color: borderColor, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color:      Color(0x08000000),
            blurRadius: 6,
            offset:     Offset(0, 2),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: () => _onOption(idx),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // صحیح/غلط آئیکن — صرف جواب کے بعد اور صرف متعلقہ آپشن پر
              if (_answered && (isAnswer || isTapped)) ...[
                Icon(
                  isAnswer
                      ? Icons.check_circle_rounded
                      : Icons.cancel_rounded,
                  color: isAnswer
                      ? AppTheme.success
                      : const Color(0xFFFF3B30),
                  size: 20,
                ),
                const SizedBox(width: 8),
              ],
              Text(q.options[idx], style: optStyle),
            ],
          ),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // نتیجہ کا نظارہ
  // ──────────────────────────────────────────────────────────
  Widget _resultView() {
    final int   total   = _questions.length;
    final bool  perfect = _score == total;

    // emoji اور پیغام اسکور کے مطابق
    final String emoji;
    final String message;

    if (total == 0) {
      emoji   = '📖';
      message = AppStrings.t('quiz_no_letters');
    } else if (perfect) {
      emoji   = '🌟';
      message = AppStrings.t('perfect_msg');
    } else if (_score >= (total * 0.6).ceil()) {
      emoji   = '⭐';
      message = AppStrings.t('quiz_good_result');
    } else {
      emoji   = '🌱';
      message = AppStrings.t('quiz_keep_trying');
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            // ── بڑا emoji ──────────────────────────────────
            Text(emoji, style: const TextStyle(fontSize: 72)),
            const SizedBox(height: 20),

            // ── اسکور — "4 / 5" لہجہ رنگ میں ───────────────
            Text(
              AppStrings.t('score'),
              style: AppStrings.uiStyle(
                fontSize:   16,
                fontWeight: FontWeight.w500,
                color:      AppTheme.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              '$_score / $total',
              style: TextStyle(
                color:      widget.accentColor,
                fontSize:   56,
                fontWeight: FontWeight.w900,
                height:     1.0,
              ),
            ),
            const SizedBox(height: 16),

            // ── اردو پیغام ────────────────────────────────
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color:      AppTheme.textDark,
                fontSize:   17,
                fontWeight: FontWeight.w600,
                height:     1.55,
              ),
            ),
            const SizedBox(height: 36),

            // ── دوبارہ کوشش بٹن (solid) ───────────────────
            _ResultButton(
              label:  AppStrings.t('retry'),
              icon:   Icons.refresh_rounded,
              filled: true,
              color:  widget.accentColor,
              onTap:  _retry,
            ),
            const SizedBox(height: 12),

            // ── واپس بٹن (outline) ────────────────────────
            _ResultButton(
              label:  AppStrings.t('back'),
              icon:   Icons.arrow_back_ios_new_rounded,
              filled: false,
              color:  widget.accentColor,
              onTap:  () => Navigator.pop(context),
            ),

          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// نتیجہ اسکرین بٹن — solid یا outline
// ─────────────────────────────────────────────────────────────
class _ResultButton extends StatelessWidget {
  final String       label;
  final IconData     icon;
  final bool         filled;
  final Color        color;
  final VoidCallback onTap;

  const _ResultButton({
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
          color:        filled ? color : Colors.transparent,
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
                    color:      color.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset:     const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: filled ? Colors.white : color,
              size:  18,
            ),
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
