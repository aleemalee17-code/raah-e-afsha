// ============================================================
//  Lesson Detail Screen — ایک سبق کی تفصیل
//
//  تین مراحل:
//  1. لوڈنگ   — GET /lessons/{lessonId} کا انتظار
//  2. ہدایت   — استاد کی ہدایت کارڈ + "سبق شروع کریں" بٹن
//  3. حروف    — فلیش کارڈ (Amiri) + چِپ پٹی + بٹن
//
//  نیویگیشن (تمام RTL):
//   • فلیش کارڈ پر سوائپ: بائیں = اگلا، دائیں = پچھلا
//   • کارڈ کے کنارے تیر:  بائیں تیر = اگلا، دائیں تیر = پچھلا
//   • چِپ پر ٹیپ = براہ راست اس حرف پر جانا
//   • چِپ پٹی دائیں سے بائیں اسکرول ہوتی ہے (حرف 0 دائیں طرف)
// ============================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Amiri عربی خط
import 'app_strings.dart';
import 'app_theme.dart';
import 'api_service.dart';      // fetchLessonDetail, ApiLessonDetail
import 'language_service.dart';
import 'letter_data.dart';      // LetterData
import 'progress_service.dart'; // ProgressService — مقامی پیش رفت
import 'takhti_screen.dart';    // TakhtiScreen
import 'quiz_screen.dart';            // QuizScreen — کوئز / دہرائی
import 'widgets/language_toggle_button.dart';
import 'widgets/pressable_button.dart'; // PressableButton — ٹیپ پر scale

// سبق کی اسکرین کے مراحل
enum _Phase { loading, hidayat, letters, error }

// ─────────────────────────────────────────────────────────────
// اسکرین — lessonId سے API کال کر کے خود ڈیٹا لاتی ہے
// ─────────────────────────────────────────────────────────────
class LessonDetailScreen extends StatefulWidget {
  final String lessonCode;  // "قاعدہ-01"
  final String title;       // "مفرد حروف بالترتیب"
  final String lessonId;    // "QQ-01" — GET /lessons/{id} کے لیے
  final Color  accentColor; // کارڈ کا لہجہ رنگ — چِپ اور تختی بٹن کے لیے

  const LessonDetailScreen({
    super.key,
    required this.lessonCode,
    required this.title,
    required this.lessonId,
    this.accentColor = AppTheme.purple,
  });

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

// LanguageListener: زبان بدلنے پر UI تازہ
class _LessonDetailScreenState extends State<LessonDetailScreen>
    with LanguageListener<LessonDetailScreen> {
  _Phase           _phase     = _Phase.loading;
  String           _hidayat   = '';   // اردو ہدایت
  String           _hidayatEn = '';   // انگریزی ہدایت
  String           _titleEn   = '';   // انگریزی عنوان (API سے)
  List<LetterData> _letters   = [];
  int              _index     = 0;
  String?          _errorMsg;

  // زبان کے مطابق ہدایت
  String get _displayHidayat =>
      AppStrings.isUrdu ? _hidayat : (_hidayatEn.isNotEmpty ? _hidayatEn : _hidayat);

  // زبان کے مطابق عنوان
  String get _displayTitle =>
      AppStrings.isUrdu ? widget.title : (_titleEn.isNotEmpty ? _titleEn : widget.title);

  // چِپ پٹی کا اسکرول کنٹرولر — RTL اسکرول کے لیے
  late final ScrollController _chipScroll;

  // ──────────────────────────────────────────────────────────
  // آسان رسائی — computed getters
  // ──────────────────────────────────────────────────────────
  LetterData get _current => _letters[_index];
  bool       get _isFirst => _index == 0;
  bool       get _isLast  => _index == _letters.length - 1;

  // RTL: بائیں = اگلا، دائیں = پچھلا
  void _goNext() { if (!_isLast)  _setIndex(_index + 1); }
  void _goPrev() { if (!_isFirst) _setIndex(_index - 1); }

  // ──────────────────────────────────────────────────────────
  // "اب آپ بولیں" بٹن کا عمل:
  //  1. حرف مکمل کریں → ستارہ ملے تو مبارکباد دکھائیں
  //  2. آخری حرف نیا مکمل ہوا اور سبق ابھی مکمل نہیں
  //     → 600ms بعد کوئز خودبخود کھلے (completion flow)
  //  3. آخری نہیں → اگلے حرف پر جائیں
  // ──────────────────────────────────────────────────────────
  Future<void> _onSpeak() async {
    final bool isNew = await ProgressService.instance.markLetterDone(
      widget.lessonId, _index, _letters.length,
    );
    if (!mounted) return;

    if (isNew) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 18),
              const SizedBox(width: 8),
              Text(
                AppStrings.t('star_earned'),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          duration:        const Duration(milliseconds: 1600),
          behavior:        SnackBarBehavior.floating,
          backgroundColor: AppTheme.purple,
          margin:          const EdgeInsets.fromLTRB(20, 0, 20, 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 6,
        ),
      );
    }

    // آخری حرف نیا مکمل → کوئز کھولیں (سبق پہلے سے مکمل نہ ہو)
    if (isNew &&
        _isLast &&
        !ProgressService.instance.isLessonCompleted(widget.lessonId)) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) _launchCompletionQuiz();
      });
      return; // _goNext() نہیں
    }

    // عام حرف → اگلے پر جائیں
    if (!_isLast) _goNext();
  }

  // index بدلنا + چِپ پٹی کو اسکرول کرنا + رزیومی محفوظ کرنا
  void _setIndex(int i) {
    setState(() => _index = i);
    _scrollToChip(i);
    // آخری مقام فون پر محفوظ — اگلی بار یہیں سے شروع ہوگا
    ProgressService.instance.saveResumeIndex(widget.lessonId, i);
  }

  // AppBar ترقی پٹی — مکمل حروف کی بنیاد پر (index نہیں)
  // ہر نئے ستارے پر بڑھتا ہے، کوئز کے بعد 100% تک پہنچتا ہے
  double get _progressValue {
    if (_phase == _Phase.letters && _letters.isNotEmpty) {
      final done = ProgressService.instance.getStarCount(widget.lessonId);
      return (done / _letters.length).clamp(0.0, 1.0);
    }
    return 0;
  }

  @override
  void initState() {
    super.initState();
    _chipScroll = ScrollController();
    _loadDetail();
  }

  @override
  void dispose() {
    _chipScroll.dispose();
    super.dispose();
  }

  // ──────────────────────────────────────────────────────────
  // چِپ پٹی کو موجودہ حرف پر اسکرول کرنا
  // reverse: true والی ListView میں item[i] کا offset = i * itemWidth
  // ──────────────────────────────────────────────────────────
  void _scrollToChip(int i) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_chipScroll.hasClients) return;
      const double chipW  = 90.0; // چِپ کی چوڑائی
      const double hPad   = 4.0;  // ہر چِپ کے دونوں طرف padding
      const double itemW  = chipW + hPad * 2; // مجموعی چوڑائی فی چِپ
      final double vp     = _chipScroll.position.viewportDimension;
      // reverse: true میں item[i] position 0 (دائیں) سے شروع ہوتا ہے
      final double target = (i * itemW) - vp / 2.0 + chipW / 2.0;
      _chipScroll.animateTo(
        target.clamp(0.0, _chipScroll.position.maxScrollExtent),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    });
  }

  // ──────────────────────────────────────────────────────────
  // GET /lessons/{lessonId} — ہدایت اور تختی حروف لانا
  // ──────────────────────────────────────────────────────────
  Future<void> _loadDetail() async {
    setState(() { _phase = _Phase.loading; _errorMsg = null; });

    try {
      final detail = await fetchLessonDetail(widget.lessonId);
      if (!mounted) return;

      final letters = detail.takhtiLetters
          .map((l) => LetterData(arabic: l, name: _letterName(l)))
          .toList();

      // سبق میٹا ڈیٹا + کل حروف محفوظ کریں — پیش رفت اسکرین کے لیے
      final finalLetters = letters.isNotEmpty
          ? letters
          : [LetterData(arabic: widget.title, name: '')];
      await ProgressService.instance.saveLessonMeta(
          widget.lessonId, widget.lessonCode, widget.title);
      await ProgressService.instance.saveTotalLetters(
          widget.lessonId, finalLetters.length);

      // محفوظ شدہ مقام سے شروع کریں (clamp: اگر سبق بدلا ہو)
      final resume = ProgressService.instance
          .getResumeIndex(widget.lessonId)
          .clamp(0, finalLetters.length - 1);

      if (!mounted) return;
      setState(() {
        _hidayat   = detail.hidayat;
        _hidayatEn = detail.hidayatEn;
        _titleEn   = detail.lessonTitleEn;
        _letters   = finalLetters;
        _index     = resume;
        _phase     = _Phase.hidayat;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _errorMsg = e.toString(); _phase = _Phase.error; });
    }
  }

  // ──────────────────────────────────────────────────────────
  // عربی حرف → اردو نام  (نامعلوم کے لیے خود حرف واپس کرو)
  // ──────────────────────────────────────────────────────────
  // kArabicLetterNames مشترکہ نقشہ (letter_data.dart) — مفرد حروف کے عربی نام
  // مرکب / ملے ہوئے حروف کے لیے '' واپس کرتا ہے (نام نہیں دکھے گا)
  String _letterName(String letter) =>
      kArabicLetterNames[letter] ?? '';

  // ──────────────────────────────────────────────────────────
  // build — مرحلے کے مطابق ویو
  // ──────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final Widget body;
    if (_phase == _Phase.loading) {
      body = _buildLoading();
    } else if (_phase == _Phase.hidayat) {
      body = _buildHidayat();
    } else if (_phase == _Phase.letters) {
      body = _buildLetters();
    } else {
      body = _buildError();
    }

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: _appBar(),
      body: SafeArea(top: false, child: body),
    );
  }

  // ──────────────────────────────────────────────────────────
  // AppBar — واپس · عنوان · ترقی پٹی · تختی بٹن
  // ──────────────────────────────────────────────────────────
  PreferredSizeWidget _appBar() {
    return AppBar(
      backgroundColor:  AppTheme.bg,
      elevation:        0,
      surfaceTintColor: Colors.transparent,
      toolbarHeight:    68,

      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded,
            color: AppTheme.textDark, size: 20),
        onPressed: () => Navigator.pop(context),
      ),

      // تختی + کوئز + زبان بٹن — حروف مرحلے میں سب دکھائیں
      actions: _phase == _Phase.letters && _letters.isNotEmpty
          ? [
              // کوئز بٹن
              _appBarAction(
                icon:  Icons.quiz_rounded,
                label: AppStrings.t('quiz'),
                onTap: _openQuiz,
              ),
              // تختی بٹن
              _appBarAction(
                icon:         Icons.grid_view_rounded,
                label:        AppStrings.t('takhti'),
                onTap:        _openTakhti,
                rightPadding: 4,
              ),
              // زبان بٹن
              const Padding(
                padding: EdgeInsets.only(right: 8),
                child:   LanguageToggleButton(),
              ),
            ]
          : [
              const Padding(
                padding: EdgeInsets.only(right: 12),
                child:   LanguageToggleButton(),
              ),
            ],

      centerTitle: true,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.lessonCode, style: AppTheme.label),
          const SizedBox(height: 2),
          // زبان کے مطابق عنوان
          Text(_displayTitle, style: AppTheme.screenTitle),
        ],
      ),

      // لہجہ رنگ کی باریک ترقی پٹی
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(3),
        child: LinearProgressIndicator(
          value:           _progressValue,
          minHeight:       3,
          backgroundColor: widget.accentColor.withValues(alpha: 0.12),
          valueColor: AlwaysStoppedAnimation<Color>(widget.accentColor),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // مرحلہ ۱ — لوڈنگ
  // ══════════════════════════════════════════════════════════
  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(
            color:       widget.accentColor,
            strokeWidth: 2.5,
          ),
          const SizedBox(height: 16),
          Text(AppStrings.t('loading_lesson'), style: AppTheme.label),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // مرحلہ ۲ — استاد کی ہدایت کارڈ
  // ══════════════════════════════════════════════════════════
  Widget _buildHidayat() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // ہدایت کا کارڈ — اسکرول ہو سکتا ہے
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: widget.accentColor.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: widget.accentColor.withValues(alpha: 0.18),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // "استاد کی ہدایت" عنوان
                    Row(
                      children: [
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: widget.accentColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.lightbulb_rounded,
                              color: widget.accentColor, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          AppStrings.t('teacher_guidance'),
                          style: AppStrings.uiStyle(
                            fontSize:   15,
                            fontWeight: FontWeight.w700,
                            color:      widget.accentColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // ہدایت متن — زبان کے مطابق
                    Directionality(
                      textDirection: AppStrings.isUrdu
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      child: Text(
                        _displayHidayat,
                        style: AppStrings.isUrdu
                            ? AppTheme.urduStyle(height: 2.0)
                            : AppStrings.uiStyle(fontSize: 14, height: 1.6),
                        textAlign: AppStrings.isUrdu
                            ? TextAlign.right
                            : TextAlign.left,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          _outlineButton(
            icon:  Icons.volume_up_rounded,
            label: AppStrings.t('listen'),
            onTap: null, // TODO Phase 5: آڈیو پلے بیک
          ),
          const SizedBox(height: 12),

          // سبق شروع کریں — حروف مرحلے پر جانا، چِپ 0 پر اسکرول
          _solidButton(
            icon:  Icons.play_arrow_rounded,
            label: AppStrings.t('start_lesson'),
            onTap: () {
              setState(() => _phase = _Phase.letters);
              // حروف ویو بننے کے بعد پہلی چِپ پر اسکرول کریں
              WidgetsBinding.instance.addPostFrameCallback(
                  (_) => _scrollToChip(0));
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // مرحلہ ۳ — فلیش کارڈ + چِپ پٹی + ریکارڈ بٹن
  // ══════════════════════════════════════════════════════════
  Widget _buildLetters() {
    return Column(
      children: [
        const SizedBox(height: 20),

        // ── فلیش کارڈ — سوائپ + تیر سے نیویگیشن ─────────────
        Expanded(
          flex: 4,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragEnd: (details) {
              if (details.primaryVelocity == null) return;
              // RTL: بائیں سوائپ (منفی velocity) = اگلا
              //      دائیں سوائپ (مثبت velocity) = پچھلا
              if (details.primaryVelocity! < 0) { _goNext(); }
              else                              { _goPrev(); }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _flashCard(),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // ── حرف کا عربی نام — Amiri خط، نرم fade تبدیلی ──────
        SizedBox(
          height: 28,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: (_current.name.isNotEmpty &&
                    _current.name != _current.arabic)
                ? Text(
                    _current.name,
                    key:      ValueKey(_current.name),
                    style:    AppTheme.arabicStyle(
                      fontSize:   18,
                      color:      AppTheme.textMuted,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                  )
                : const SizedBox.shrink(key: ValueKey('_empty')),
          ),
        ),

        const SizedBox(height: 12),

        // ── چِپ پٹی — RTL اسکرول، ~3 چِپ نظر آتے ہیں ─────────
        _chipStrip(),

        const SizedBox(height: 20),

        // ── بٹن قطار — "سنیں" + "اب آپ بولیں" برابر چوڑائی ──
        _actionRow(),

        const SizedBox(height: 20),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════
  // مرحلہ ۴ — غلطی ویو
  // ══════════════════════════════════════════════════════════
  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                color: AppTheme.purple.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.wifi_off_rounded,
                  color: AppTheme.textMuted, size: 34),
            ),
            const SizedBox(height: 18),
            Text(AppStrings.t('lesson_load_error'),
                style: AppTheme.subheading,
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(AppStrings.t('please_retry'),
                style: AppTheme.label,
                textAlign: TextAlign.center),
            if (_errorMsg != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorMsg!,
                style: const TextStyle(
                  color: AppTheme.textMuted, fontSize: 11,
                ),
                textAlign: TextAlign.center,
                maxLines:  3,
                overflow:  TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 28),
            GestureDetector(
              onTap: _loadDetail,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 28, vertical: 13),
                decoration: BoxDecoration(
                  color:        AppTheme.purple,
                  borderRadius: BorderRadius.circular(99),
                  boxShadow: [
                    BoxShadow(
                      color:      AppTheme.purple.withValues(alpha: 0.28),
                      blurRadius: 12,
                      offset:     const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.refresh_rounded,
                        color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text(AppStrings.t('retry'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14, fontWeight: FontWeight.w600,
                        )),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // فلیش کارڈ
  //  • وسط: سیاہ عربی حرف — Amiri 108px (پہلے 140px سے چھوٹا)
  //  • اوپر دائیں: "۱ / ۲۹" کاؤنٹر
  //  • نیچے بائیں: گول "سنیں" بٹن
  //  • دائیں کنارہ: پچھلا حرف تیر (RTL: دائیں = پچھلا)
  //  • بائیں کنارہ: اگلا حرف تیر  (RTL: بائیں = اگلا)
  // ──────────────────────────────────────────────────────────
  Widget _flashCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color:        AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color:        Color(0x10000000),
            blurRadius:   20,
            offset:       Offset(0, 6),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Stack(
        children: [
          // ── وسط: بڑا سیاہ عربی حرف — حرف بدلنے پر fade+scale ─
          // AnimatedSwitcher: ValueKey حرف پر → نئے حرف پر نرم ظہور
          Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.88, end: 1.0).animate(
                    CurvedAnimation(parent: anim, curve: Curves.easeOut)),
                  child: child,
                ),
              ),
              child: FittedBox(
                key: ValueKey(_current.arabic), // حرف بدلنے پر switch
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(56, 36, 56, 36),
                  child: Text(
                    _current.arabic,
                    style: GoogleFonts.amiri(
                      color:      const Color(0xFF1A1A1A),
                      fontSize:   108,
                      fontWeight: FontWeight.w700,
                      height:     1.2,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── اوپر دائیں: "۱ / ۲۹" کاؤنٹر ───────────────────
          Positioned(
            top: 14, right: 16,
            child: Text(
              '${_index + 1} / ${_letters.length}',
              style: AppTheme.label,
            ),
          ),

          // ── نیچے بائیں: گول "سنیں" بٹن ─────────────────────
          Positioned(
            bottom: 14, left: 14,
            child: _circularListenButton(),
          ),

          // ── دائیں کنارہ: پچھلا حرف (RTL: دائیں = پچھلا) ────
          Positioned(
            right: 10, top: 0, bottom: 0,
            child: Center(
              child: _arrowButton(
                Icons.chevron_right_rounded,
                _isFirst ? null : _goPrev,
              ),
            ),
          ),

          // ── بائیں کنارہ: اگلا حرف (RTL: بائیں = اگلا) ───────
          Positioned(
            left: 10, top: 0, bottom: 0,
            child: Center(
              child: _arrowButton(
                Icons.chevron_left_rounded,
                _isLast ? null : _goNext,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // نیویگیشن تیر بٹن — فعال: لہجہ رنگ، غیر فعال: مدھم
  // ──────────────────────────────────────────────────────────
  Widget _arrowButton(IconData icon, VoidCallback? onTap) {
    final bool enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: enabled
              ? widget.accentColor.withValues(alpha: 0.10)
              : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: enabled
              ? widget.accentColor.withValues(alpha: 0.75)
              : AppTheme.locked.withValues(alpha: 0.45),
          size: 26,
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // گول "سنیں" بٹن — Phase 5 میں آڈیو پلے بیک
  // ──────────────────────────────────────────────────────────
  Widget _circularListenButton() {
    return GestureDetector(
      onTap: null, // TODO Phase 5: آڈیو پلے بیک
      child: Container(
        width: 48, height: 48,
        decoration: BoxDecoration(
          color:  widget.accentColor.withValues(alpha: 0.10),
          shape:  BoxShape.circle,
          border: Border.all(
            color: widget.accentColor.withValues(alpha: 0.35),
            width: 1.5,
          ),
        ),
        child: Icon(
          Icons.volume_up_rounded,
          color: widget.accentColor,
          size:  22,
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // چِپ پٹی — RTL افقی اسکرول، ~3 چِپ ایک وقت میں نظر آتے ہیں
  //
  //  reverse: true  → item[0] دائیں طرف (RTL فطری ترتیب)
  //  ہر چِپ: 90×90px — بڑے تاکہ صرف 3 ہی آئیں
  //  _scrollToChip(i) موجودہ چِپ کو وسط میں لاتا ہے
  // ──────────────────────────────────────────────────────────
  Widget _chipStrip() {
    if (_letters.length <= 1) return const SizedBox(height: 90);

    return SizedBox(
      height: 90,
      child: ListView.builder(
        // RTL ترتیب: item[0] دائیں، item[N-1] بائیں
        reverse:          true,
        scrollDirection:  Axis.horizontal,
        controller:       _chipScroll,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _letters.length,
        itemBuilder: (_, i) => Padding(
          // 4px دونوں طرف = مجموعی 8px gap
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: GestureDetector(
            onTap: () => _setIndex(i),
            child: _chip(i),
          ),
        ),
      ),
    );
  }

  // ایک چِپ — 90×90px مربع
  // موجودہ: لہجہ رنگ border 2px + ہلکا پس منظر
  // باقی:   سرمئی border 1px + سفید پس منظر
  Widget _chip(int i) {
    final bool  isCurrent = i == _index;
    final Color accent    = widget.accentColor;

    return Container(
      width: 90, height: 90,
      decoration: BoxDecoration(
        color: isCurrent
            ? accent.withValues(alpha: 0.10)
            : AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCurrent ? accent : AppTheme.locked.withValues(alpha: 0.80),
          width: isCurrent ? 2.0 : 1.0,
        ),
        boxShadow: isCurrent
            ? null
            : const [
                BoxShadow(
                  color:      Color(0x08000000),
                  blurRadius: 4,
                  offset:     Offset(0, 2),
                ),
              ],
      ),
      child: Center(
        child: Text(
          _letters[i].arabic,
          style: GoogleFonts.amiri(
            color:      const Color(0xFF1A1A1A),
            fontSize:   30,
            fontWeight: FontWeight.w700,
            height:     1.0,
          ),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // بٹن قطار — "سنیں" + "اب آپ بولیں" برابر چوڑائی، 64px اونچائی
  // ──────────────────────────────────────────────────────────
  Widget _actionRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(child: _listenButton()),
          const SizedBox(width: 12),
          Expanded(child: _speakButton()),
        ],
      ),
    );
  }

  // "سنیں" بٹن — ثانوی، 64px، Phase 5 placeholder
  Widget _listenButton() {
    return PressableButton(
      onTap: null, // TODO Phase 5: آڈیو پلے بیک
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color:        widget.accentColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.accentColor.withValues(alpha: 0.35),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.volume_up_rounded,
                color: widget.accentColor, size: 24),
            const SizedBox(width: 8),
            Text(
              AppStrings.t('listen'),
              style: TextStyle(
                color:      widget.accentColor,
                fontSize:   17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // "اب آپ بولیں" بٹن — بنیادی، 64px، Phase 5 placeholder
  Widget _speakButton() {
    return PressableButton(
      onTap: _onSpeak, // حرف مکمل + اگلا حرف — آواز Phase 5 میں
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color:        AppTheme.purple,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color:      AppTheme.purple.withValues(alpha: 0.28),
              blurRadius: 12,
              offset:     const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.mic_rounded, color: Colors.white, size: 24),
            const SizedBox(width: 8),
            Text(
              AppStrings.t('speak_now'),
              style: const TextStyle(
                color:      Colors.white,
                fontSize:   17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // مشترکہ بٹن — ہدایت اسکرین کے لیے (outline اور solid)
  // ──────────────────────────────────────────────────────────

  Widget _outlineButton({
    required IconData      icon,
    required String        label,
    required VoidCallback? onTap,
  }) {
    return PressableButton(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: AppTheme.purple.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: AppTheme.purple.withValues(alpha: 0.30),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppTheme.purple, size: 22),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color:      AppTheme.purple,
                fontSize:   15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _solidButton({
    required IconData      icon,
    required String        label,
    required VoidCallback? onTap,
  }) {
    return PressableButton(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color:        AppTheme.purple,
          borderRadius: BorderRadius.circular(99),
          boxShadow: [
            BoxShadow(
              color:      AppTheme.purple.withValues(alpha: 0.28),
              blurRadius: 12,
              offset:     const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color:      Colors.white,
                fontSize:   15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // AppBar compact action بٹن — آئیکن + لیبل
  // ──────────────────────────────────────────────────────────
  Widget _appBarAction({
    required IconData  icon,
    required String    label,
    required VoidCallback onTap,
    double rightPadding = 0,
  }) {
    return Padding(
      padding: EdgeInsets.only(right: rightPadding),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: widget.accentColor),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color:      widget.accentColor,
                  fontSize:   13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // تختی اسکرین کھولنا — تمام حروف گرڈ میں
  // ──────────────────────────────────────────────────────────
  void _openTakhti() {
    // تختی badge ٹریک کریں — fire-and-forget (await ضروری نہیں)
    ProgressService.instance.markTakhtiOpened();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TakhtiScreen(
          lessonCode:  widget.lessonCode,
          title:       widget.title,
          titleEn:     _titleEn,
          letters:     _letters,
          accentColor: widget.accentColor,
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // AppBar کوئز بٹن — دستی کوئز (completion mode نہیں)
  // ──────────────────────────────────────────────────────────
  void _openQuiz() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          lessonId:    widget.lessonId,
          lessonCode:  widget.lessonCode,
          title:       widget.title,
          titleEn:     _titleEn,
          letters:     _letters,
          accentColor: widget.accentColor,
          // completionMode: false (ڈیفالٹ) — نتیجہ QuizScreen میں
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // آخری حرف مکمل → کوئز (completion mode: true)
  // کوئز کے بعد LessonCompleteScreen کھلے گی
  // ──────────────────────────────────────────────────────────
  void _launchCompletionQuiz() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          lessonId:       widget.lessonId,
          lessonCode:     widget.lessonCode,
          title:          widget.title,
          titleEn:        _titleEn,
          letters:        _letters,
          accentColor:    widget.accentColor,
          completionMode: true, // کوئز کے بعد سبق مکمل اسکرین
        ),
      ),
    );
  }
}
