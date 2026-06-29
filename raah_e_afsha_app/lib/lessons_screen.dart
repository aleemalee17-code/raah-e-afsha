// ============================================================
//  Lessons Screen — اسباق کی فہرست
//  ہر کارڈ کا اپنا الگ لہجہ رنگ ہے (6 رنگوں کا دور)
//  دائیں: گول نمبر بیج | بیچ: عنوان | بائیں: Amiri نمونہ حرف ٹائل
//
//  bilingual: titleEn — انگریزی موڈ میں سبق عنوان
//  LanguageListener: زبان بدلنے پر خودبخود rebuild
//
//  پیش رفت:
//   • مکمل سبق → سبز چیک بیج + "مکمل" لیبل + ستارے
//   • جاری سبق → پروگریس بار + فیصد
//   • نیا سبق  → "شروع" چِپ
//   • سبق سے واپسی پر پیش رفت تازہ ہوتی ہے (API دوبارہ نہیں)
// ============================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Amiri عربی خط
import 'app_strings.dart';
import 'app_theme.dart';
import 'api_service.dart';          // ApiLesson, fetchLessons()
import 'language_service.dart';
import 'lesson_detail_screen.dart'; // LessonDetailScreen
import 'progress_service.dart';     // ProgressService
import 'widgets/language_toggle_button.dart';
import 'widgets/pressable_button.dart'; // PressableButton — ٹیپ scale

// ─────────────────────────────────────────────────────────────
// 6 لہجہ رنگ — ہر سبق کو باری باری ملتے ہیں
// ─────────────────────────────────────────────────────────────
const _kAccents = <Color>[
  Color(0xFF7C5CD6), // بنفشی
  Color(0xFF34A853), // سبز
  Color(0xFFF4A622), // زرد
  Color(0xFF1AA89A), // فیروزی
  Color(0xFFE8593C), // مرجانی
  Color(0xFF3B8BD4), // نیلا
];

// ─────────────────────────────────────────────────────────────
// فہرست دکھانے کا ماڈل — API ڈیٹا + پیش رفت سے بنتا ہے
// ─────────────────────────────────────────────────────────────
class LessonData {
  final String  lessonId;      // "QQ-01"
  final int     number;
  final String  code;          // "قاعدہ-01"
  final String  title;         // اردو عنوان
  final String  titleEn;       // انگریزی عنوان
  final String  subtitle;      // سبق کی قسم — زبان کے مطابق
  final String  displayTitle;  // اردو عنوان (LessonDetailScreen کے لیے)
  final double? progress;      // null = شروع نہیں، 0–1 = جاری / مکمل
  final Color   accentColor;
  final String  sampleLetter;  // نمونہ عربی حرف
  final bool    isCompleted;
  final int     earnedStars;
  final int?    totalLetters;

  const LessonData({
    required this.lessonId,
    required this.number,
    required this.code,
    required this.title,
    required this.titleEn,
    required this.subtitle,
    required this.displayTitle,
    required this.accentColor,
    required this.sampleLetter,
    this.progress,
    this.isCompleted  = false,
    this.earnedStars  = 0,
    this.totalLetters,
  });

  // بٹن متن — زبان کے مطابق AppStrings.t سے
  String get buttonLabel {
    if (isCompleted)      return AppStrings.t('re_read');
    if (progress != null) return AppStrings.t('continue_btn');
    return AppStrings.t('start_btn');
  }
}

// ─────────────────────────────────────────────────────────────
// اسباق کی فہرست اسکرین
// LanguageListener: زبان بدلنے پر خودبخود rebuild
// ─────────────────────────────────────────────────────────────
class LessonsScreen extends StatefulWidget {
  const LessonsScreen({super.key});

  @override
  State<LessonsScreen> createState() => _LessonsScreenState();
}

class _LessonsScreenState extends State<LessonsScreen>
    with LanguageListener<LessonsScreen> {

  bool             _isLoading   = true;
  String?          _error;
  List<LessonData> _lessons     = [];
  List<ApiLesson>  _apiCache    = [];
  int              _listLoadKey = 0;

  @override
  void initState() {
    super.initState();
    _loadLessons();
  }

  // ──────────────────────────────────────────────────────────
  // GET /lessons
  // ──────────────────────────────────────────────────────────
  Future<void> _loadLessons() async {
    setState(() { _isLoading = true; _error = null; });

    try {
      final apiLessons = await fetchLessons();
      if (!mounted) return;

      _apiCache = apiLessons;
      await ProgressService.instance.saveTotalLessons(apiLessons.length);

      setState(() {
        _listLoadKey++;
        _lessons   = _buildDisplay();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  List<LessonData> _buildDisplay() {
    return _apiCache
        .asMap()
        .entries
        .map((e) => _toDisplay(e.value, e.key))
        .toList();
  }

  // سبق سے واپسی پر پیش رفت تازہ کرنا (بغیر API)
  void _refreshProgress() {
    if (!mounted || _apiCache.isEmpty) return;
    setState(() => _lessons = _buildDisplay());
  }

  // ──────────────────────────────────────────────────────────
  // ApiLesson → LessonData
  // ──────────────────────────────────────────────────────────
  LessonData _toDisplay(ApiLesson api, int index) {
    final id        = api.lessonId;
    final completed = ProgressService.instance.isLessonCompleted(id);
    final started   = ProgressService.instance.isLessonStarted(id);
    final prog      = ProgressService.instance.getLessonProgress(id);
    final stars     = ProgressService.instance.getStarCount(id);
    final totalL    = ProgressService.instance.getTotalLetters(id);

    return LessonData(
      lessonId:     id,
      number:       api.lessonNumber,
      code:         'قاعدہ-${api.lessonNumber.toString().padLeft(2, '0')}',
      title:        api.lessonTitle,
      titleEn:      api.lessonTitleEn,
      // subtitle: lesson_type کو زبان کے مطابق لیبل — AppStrings.t سے
      subtitle:     AppStrings.t('type_${api.lessonType.toLowerCase()}'),
      displayTitle: api.lessonTitle, // LessonDetailScreen کو ہمیشہ اردو
      accentColor:  _kAccents[index % _kAccents.length],
      sampleLetter: _sampleLetter(api.lessonNumber),
      progress:     completed ? 1.0 : (started ? prog : null),
      isCompleted:  completed,
      earnedStars:  stars,
      totalLetters: totalL,
    );
  }

  String _sampleLetter(int n) {
    const map = <int, String>{
      1: 'ا',  2: 'ء',  3: 'ـبـ', 4: 'عا', 5: 'بَ',
      6: 'بًا', 7: 'بِ', 8: 'بٍ',  9: 'بُ', 10: 'بٌ',
      11: 'اَبْ',     12: 'اَرَّ',    13: 'بَا',
      14: 'بَوْ',     15: 'بٰ',       16: 'مِنْ اٰمَنَ',
      17: 'مَنْ يَّقُوْلُ',           18: 'مِنْۢ بَعْدِ',
      19: 'اَنْتُمْ',                 20: 'نُوْحُ ِۨابْنَهٗ',
      21: 'اَللّٰهُ',  22: 'الٓمٓ',   23: 'يَبْصُۜطُ',
      24: 'جَعَلَ',
    };
    return map[n] ?? 'ب';
  }

  // ──────────────────────────────────────────────────────────
  // سبق تفصیل کھولنا
  // ──────────────────────────────────────────────────────────
  Future<void> _openLesson(BuildContext ctx, LessonData lesson) async {
    await Navigator.push(
      ctx,
      MaterialPageRoute(
        builder: (_) => LessonDetailScreen(
          lessonCode:  lesson.code,
          title:       lesson.displayTitle, // ہمیشہ اردو — LessonDetailScreen خود titleEn لاتا ہے
          lessonId:    lesson.lessonId,
          accentColor: lesson.accentColor,
        ),
      ),
    );
    _refreshProgress();
  }

  // آج کا سبق
  LessonData? get _todayLesson {
    for (final l in _lessons) {
      if (l.progress != null && !l.isCompleted) return l;
    }
    for (final l in _lessons) {
      if (!l.isCompleted) return l;
    }
    return _lessons.isNotEmpty ? _lessons.first : null;
  }

  // ──────────────────────────────────────────────────────────
  // build
  // ──────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    if (_isLoading) return _loadingView(context);
    if (_error != null) return _errorView(context);
    return _listView(context);
  }

  // ══════════════════════════════════════════════════════════
  // لوڈنگ ویو
  // ══════════════════════════════════════════════════════════
  Widget _loadingView(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: _appBar(context),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppTheme.purple),
            const SizedBox(height: 16),
            Text(AppStrings.t('loading'), style: AppTheme.label),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // غلطی ویو
  // ══════════════════════════════════════════════════════════
  Widget _errorView(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: _appBar(context),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.defaultPadding * 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  color:  AppTheme.purple.withValues(alpha: 0.08),
                  shape:  BoxShape.circle,
                ),
                child: const Icon(Icons.wifi_off_rounded,
                    color: AppTheme.textMuted, size: 34),
              ),
              const SizedBox(height: 18),
              Text(AppStrings.t('lessons_not_found'),
                  style: AppTheme.subheading, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(AppStrings.t('check_internet'),
                  style: AppTheme.label, textAlign: TextAlign.center),
              const SizedBox(height: 28),
              GestureDetector(
                onTap: _loadLessons,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 28, vertical: 13),
                  decoration: BoxDecoration(
                    color:        AppTheme.purple,
                    borderRadius: BorderRadius.circular(99),
                    boxShadow: [
                      BoxShadow(
                        color:      AppTheme.purple.withValues(alpha: 0.28),
                        blurRadius: 10,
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
                      Text(
                        AppStrings.t('retry'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14, fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // اسباق کی فہرست ویو
  // ══════════════════════════════════════════════════════════
  Widget _listView(BuildContext context) {
    final today = _todayLesson;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: _appBar(context),
      body: Directionality(
        // زبان کے مطابق سمت
        textDirection: AppStrings.dir,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.defaultPadding,
            AppTheme.defaultPadding,
            AppTheme.defaultPadding,
            36,
          ),
          children: [
            // آج کا سبق
            if (today != null) ...[
              _StaggeredCard(
                key:   ValueKey('today_$_listLoadKey'),
                index: 0,
                child: _todayCard(context, today),
              ),
              const SizedBox(height: 20),
            ],
            // مجموعی پروگریس
            _StaggeredCard(
              key:   ValueKey('progress_$_listLoadKey'),
              index: today != null ? 1 : 0,
              child: _progressCard(),
            ),
            const SizedBox(height: 22),

            Text(
              AppStrings.t('all_lessons'),
              style: AppTheme.subheading,
            ),
            const SizedBox(height: 12),

            // سبق کارڈز
            ..._lessons.asMap().entries.map((e) => _StaggeredCard(
              key:   ValueKey('lesson_${e.value.lessonId}_$_listLoadKey'),
              index: (today != null ? 2 : 1) + e.key,
              child: _lessonCard(context, e.value),
            )),
          ],
        ),
      ),
    );
  }

  // AppBar — زبان بٹن actions میں
  PreferredSizeWidget _appBar(BuildContext ctx) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () => Navigator.pop(ctx),
      ),
      title: Text(
        AppStrings.t('qaida_title'),
        style: AppStrings.uiStyle(
          fontSize:   18,
          fontWeight: FontWeight.w700,
          color:      AppTheme.textDark,
        ),
      ),
      actions: [
        // زبان بٹن
        const Padding(
          padding: EdgeInsets.only(right: 6),
          child:   LanguageToggleButton(),
        ),
        Padding(
          padding: const EdgeInsets.only(right: AppTheme.defaultPadding),
          child: const Icon(Icons.workspace_premium_rounded,
              color: AppTheme.purple, size: 24),
        ),
      ],
    );
  }

  // ──────────────────────────────────────────────────────────
  // آج کا سبق — نمایاں ہیرو کارڈ
  // ──────────────────────────────────────────────────────────
  Widget _todayCard(BuildContext ctx, LessonData today) {
    final Color  accent   = today.accentColor;
    final double progress = today.progress ?? 0;

    // زبان کے مطابق عنوان
    final String displayTitle = AppStrings.isUrdu
        ? today.title
        : (today.titleEn.isNotEmpty ? today.titleEn : today.title);

    return PressableButton(
      onTap: () => _openLesson(ctx, today),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color:        AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          border: Border.all(
            color: today.isCompleted
                ? AppTheme.success.withValues(alpha: 0.60)
                : accent,
            width: 1.5,
          ),
          boxShadow: const [
            BoxShadow(
              color:      Color(0x0D000000),
              blurRadius: 14,
              offset:     Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // بیج
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color:        accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(20),
                border:       Border.all(color: accent.withValues(alpha: 0.35)),
              ),
              child: Text(
                today.isCompleted
                    ? AppStrings.t('completed_lesson')
                    : AppStrings.t('today_lesson'),
                style: AppStrings.uiStyle(
                    fontSize: 11, fontWeight: FontWeight.w600,
                    color: accent),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        today.code,
                        style: AppStrings.uiStyle(
                            fontSize: 15, color: AppTheme.textMuted),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        displayTitle,
                        style: AppStrings.uiStyle(
                          fontSize:   20,
                          fontWeight: FontWeight.w700,
                          color:      AppTheme.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _sampleLetterTile(today.sampleLetter, accent, size: 72),
              ],
            ),
            const SizedBox(height: 14),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppStrings.t('progress'), style: AppTheme.label),
                Text(
                  '${(progress * 100).toInt()}%',
                  style: TextStyle(
                      color: accent, fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value:           progress,
                minHeight:       6,
                backgroundColor: accent.withValues(alpha: 0.12),
                valueColor:      AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
            const SizedBox(height: 16),

            // بٹن
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                color: today.isCompleted ? AppTheme.success : accent,
                borderRadius: BorderRadius.circular(99),
                boxShadow: [
                  BoxShadow(
                    color: (today.isCompleted ? AppTheme.success : accent)
                        .withValues(alpha: 0.30),
                    blurRadius: 10,
                    offset:     const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    today.buttonLabel,
                    style: const TextStyle(
                      color:      Colors.white,
                      fontSize:   14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    today.isCompleted
                        ? Icons.replay_rounded
                        : Icons.play_arrow_rounded,
                    color: Colors.white, size: 18,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // مجموعی پروگریس کارڈ
  // ──────────────────────────────────────────────────────────
  Widget _progressCard() {
    final int    total     = _lessons.length;
    final int    completed = _lessons.where((l) => l.isCompleted).length;
    final double pct       = total > 0 ? completed / total : 0;

    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.defaultPadding, vertical: 18),
      decoration: BoxDecoration(
        color:        AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: const [
          BoxShadow(
            color:      Color(0x0D000000),
            blurRadius: 14,
            offset:     Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color:        AppTheme.purple.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.track_changes_rounded,
                    color: AppTheme.purple, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${AppStrings.t('overall_progress')}  ($completed / $total)',
                  style: AppTheme.body,
                ),
              ),
              Text(
                '${(pct * 100).toStringAsFixed(1)}%',
                style: AppTheme.accentLarge,
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value:           pct,
              minHeight:       5,
              backgroundColor: AppTheme.purple.withValues(alpha: 0.10),
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.purple),
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // ایک سبق کا کارڈ
  // ──────────────────────────────────────────────────────────
  Widget _lessonCard(BuildContext ctx, LessonData lesson) {
    final bool  inProgress = lesson.progress != null && !lesson.isCompleted;
    final Color accent     = lesson.accentColor;

    // زبان کے مطابق عنوان
    final String displayTitle = AppStrings.isUrdu
        ? lesson.title
        : (lesson.titleEn.isNotEmpty ? lesson.titleEn : lesson.title);

    return PressableButton(
      onTap: () => _openLesson(ctx, lesson),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.defaultPadding, vertical: 18),
        decoration: BoxDecoration(
          color:        AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          border: Border.all(
            color: lesson.isCompleted
                ? AppTheme.success.withValues(alpha: 0.45)
                : inProgress
                    ? accent.withValues(alpha: 0.45)
                    : accent.withValues(alpha: 0.15),
            width: (lesson.isCompleted || inProgress) ? 1.5 : 1,
          ),
          boxShadow: const [
            BoxShadow(
              color:      Color(0x0A000000),
              blurRadius: 8,
              offset:     Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _numberBadge(lesson.number, accent, inProgress, lesson.isCompleted),
            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.code,
                    style: AppStrings.uiStyle(
                        fontSize: 14, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    displayTitle,
                    style: AppStrings.uiStyle(
                      fontSize:   18,
                      fontWeight: FontWeight.w700,
                      color:      AppTheme.textDark,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    lesson.subtitle,
                    style: AppStrings.uiStyle(
                        fontSize: 12, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 10),
                  if (lesson.isCompleted)
                    _completedRow(lesson.earnedStars, lesson.totalLetters)
                  else if (inProgress)
                    _progressBar(lesson.progress!, accent)
                  else
                    _startChip(accent),
                ],
              ),
            ),

            const SizedBox(width: 12),
            _sampleLetterTile(lesson.sampleLetter, accent),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // نمونہ حرف ٹائل — عربی حرف ہمیشہ Amiri
  // ──────────────────────────────────────────────────────────
  Widget _sampleLetterTile(String letter, Color accent, {double size = 56}) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color:        accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(8),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          letter,
          textAlign:     TextAlign.center,
          textDirection: TextDirection.rtl,
          style: GoogleFonts.amiri(
            color:      accent,
            fontSize:   34,
            fontWeight: FontWeight.w700,
            height:     1.1,
          ),
        ),
      ),
    );
  }

  Widget _numberBadge(int n, Color accent, bool inProgress, bool isCompleted) {
    if (isCompleted) {
      return Container(
        width: 48, height: 48,
        decoration: BoxDecoration(
          color:  AppTheme.success.withValues(alpha: 0.12),
          shape:  BoxShape.circle,
          border: Border.all(color: AppTheme.success, width: 1.5),
        ),
        child: const Center(
          child: Icon(Icons.check_rounded, color: AppTheme.success, size: 22),
        ),
      );
    }
    return Container(
      width: 48, height: 48,
      decoration: BoxDecoration(
        color:  inProgress ? accent : accent.withValues(alpha: 0.10),
        shape:  BoxShape.circle,
        border: inProgress
            ? null
            : Border.all(color: accent.withValues(alpha: 0.35), width: 1.5),
      ),
      child: Center(
        child: Text(
          n.toString().padLeft(2, '0'),
          style: TextStyle(
            color:      inProgress ? Colors.white : accent,
            fontSize:   16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  // مکمل سبق قطار
  Widget _completedRow(int earned, int? total) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color:        AppTheme.success.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: AppTheme.success.withValues(alpha: 0.40)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_rounded,
                  color: AppTheme.success, size: 12),
              const SizedBox(width: 4),
              Text(
                AppStrings.t('completed_chip'),
                style: AppStrings.uiStyle(
                  fontSize:   12,
                  fontWeight: FontWeight.w600,
                  color:      AppTheme.success,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 14),
        const SizedBox(width: 3),
        Text(
          total != null ? '$earned / $total' : '$earned',
          style: const TextStyle(
            color: Color(0xFFF59E0B), fontSize: 12, fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _progressBar(double value, Color accent) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value:           value,
              minHeight:       5,
              backgroundColor: accent.withValues(alpha: 0.12),
              valueColor:      AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${(value * 100).toInt()}%',
          style: TextStyle(
              color: accent, fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _startChip(Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color:        accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: accent.withValues(alpha: 0.30)),
      ),
      child: Text(
        AppStrings.t('start_chip'),
        style: AppStrings.uiStyle(
          fontSize:   12,
          fontWeight: FontWeight.w600,
          color:      accent,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// _StaggeredCard — فہرست لوڈ ہونے پر نرم fade+slide ظہور
// ─────────────────────────────────────────────────────────────
class _StaggeredCard extends StatefulWidget {
  final Widget child;
  final int    index;

  const _StaggeredCard({super.key, required this.child, required this.index});

  @override
  State<_StaggeredCard> createState() => _StaggeredCardState();
}

class _StaggeredCardState extends State<_StaggeredCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double>   _opacity;
  late final Animation<Offset>   _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 280),
    );
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end:   Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));

    final delay = (widget.index * 30).clamp(0, 400);
    Future.delayed(Duration(milliseconds: delay), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
