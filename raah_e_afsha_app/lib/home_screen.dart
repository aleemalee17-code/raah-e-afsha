// ============================================================
//  Home Screen — گھر کی اسکرین
//  StatefulWidget: تین ٹیب (گھر · پیش رفت · پروفائل) — IndexedStack
//
//  گھر ٹیب:
//   • اوپر: سلام قطار (اوتار · نام · ستارے)
//   • وسط:  7 زمرہ کارڈز — 2 فی قطار، آخری کارڈ پوری چوڑائی
//           ہر کارڈ اپنے رنگ کے گریڈیئنٹ میں
//           کارڈ 1 (قاعدہ) کام کرتا ہے — باقی "جلد آ رہا ہے"
//   • نیچے: Resume سیکشن — آخری کھولا سبق
//
//  پیش رفت تازہ کاری:
//   • _progressVersion پیش رفت ٹیب کھلنے پر بڑھتا ہے
//     ProgressScreen(key: ValueKey(_progressVersion)) اسے دوبارہ بناتا ہے
//   • _HomeBody StatefulWidget — سبق سے واپسی پر setState()
// ============================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';    // Amiri — واٹر مارک
import 'package:intl/intl.dart';                    // Gregorian تاریخ فارمیٹنگ
import 'package:hijri/hijri_calendar.dart';         // ہجری تاریخ
import 'app_strings.dart';
import 'app_theme.dart';
import 'avatar_data.dart';                          // AvatarOption, kAvatarOptions
import 'language_service.dart';
import 'lessons_screen.dart';                       // LessonsScreen
import 'progress_screen.dart';                      // ProgressScreen
import 'profile_screen.dart';                       // ProfileScreen
import 'progress_service.dart';                     // ProgressService
import 'widgets/app_card.dart';
import 'widgets/language_toggle_button.dart';
import 'widgets/pressable_button.dart';             // PressableButton — scale press
import 'widgets/section_title.dart';
import 'settings_screen.dart';                      // ترتیبات کی اسکرین

// ─────────────────────────────────────────────────────────────
// ہر کارڈ کا واٹر مارک انداز — _watermarkPositioned() میں render ہوتا ہے
// ─────────────────────────────────────────────────────────────
enum _WatermarkKind {
  arabicLetters,  // 1 — قرآنی قاعدہ: عربی حروف ا ب ت / ث ج ح
  openBook,       // 2 — قرآن مجید: کھلی کتاب (mushaf) آئیکن
  prayerMat,      // 3 — نماز: محراب/مصلّٰی شکل (کوئی انسانی شکل نہیں)
  duaHands,       // 4 — دعائیں: ہاتھ اٹھائے ہوئے دعا کی شکل
  hadithBook,     // 5 — احادیث: کتاب آئیکن
  urduWaqiat,     // 6 — اسلامی کہانیاں: "واقعات" اردو متن
  urduAkhlaqiyat, // 7 — اخلاق: "اخلاقیات" اردو متن
}

// ─────────────────────────────────────────────────────────────
// ہر زمرہ کارڈ کا ڈیٹا ماڈل
// ─────────────────────────────────────────────────────────────
class _CardData {
  final String         title;      // اردو عنوان
  final String         titleEn;    // انگریزی عنوان
  final String         subtitle;   // اردو ذیلی عنوان
  final String         subtitleEn; // انگریزی ذیلی عنوان
  final _WatermarkKind kind;       // واٹر مارک کی قسم — _watermarkPositioned() میں render
  final Color          colorA;     // گریڈیئنٹ آغاز (topLeft)
  final Color          colorB;     // گریڈیئنٹ انجام (bottomRight)
  final bool           available;  // false → "جلد آ رہا ہے" badge + snackbar

  const _CardData({
    required this.title,
    required this.titleEn,
    required this.subtitle,
    required this.subtitleEn,
    required this.kind,
    required this.colorA,
    required this.colorB,
    this.available = false,
  });
}

// ─────────────────────────────────────────────────────────────
// 7 زمرے — ترتیب کے مطابق، ہر ایک منفرد رنگ
// ─────────────────────────────────────────────────────────────
const _kCards = <_CardData>[
  // 1 — قرآنی قاعدہ — بنفشی — دستیاب
  _CardData(
    title:      'قرآنی قاعدہ',
    titleEn:    'Quranic Qaida',
    subtitle:   'حروف سے تجوید تک',
    subtitleEn: 'Letters to Tajweed',
    kind:       _WatermarkKind.arabicLetters,
    colorA:     Color(0xFF7C5CD6),
    colorB:     Color(0xFF9B7BE0),
    available:  true,
  ),
  // 2 — قرآن مجید — فیروزی/نیلا
  _CardData(
    title:      'قرآن مجید',
    titleEn:    'Holy Quran',
    subtitle:   'قرآن پڑھنا سیکھیں',
    subtitleEn: 'Learn to Read Quran',
    kind:       _WatermarkKind.openBook,
    colorA:     Color(0xFF0891B2),
    colorB:     Color(0xFF22D3EE),
  ),
  // 3 — نماز — سبز
  _CardData(
    title:      'نماز',
    titleEn:    'Salah',
    subtitle:   'نماز سیکھیں',
    subtitleEn: 'Learn Salah',
    kind:       _WatermarkKind.prayerMat,
    colorA:     Color(0xFF16A34A),
    colorB:     Color(0xFF4ADE80),
  ),
  // 4 — دعائیں — زرد/نارنجی
  _CardData(
    title:      'دعائیں',
    titleEn:    "Du'as",
    subtitle:   'روزمرہ کی دعائیں',
    subtitleEn: 'Daily Supplications',
    kind:       _WatermarkKind.duaHands,
    colorA:     Color(0xFFD97706),
    colorB:     Color(0xFFFBBF24),
  ),
  // 5 — احادیث — مرجانی/سرخ
  _CardData(
    title:      'احادیث',
    titleEn:    'Hadith',
    subtitle:   'نبی ﷺ کے فرمان',
    subtitleEn: "Prophet's ﷺ Sayings",
    kind:       _WatermarkKind.hadithBook,
    colorA:     Color(0xFFDC2626),
    colorB:     Color(0xFFF87171),
  ),
  // 6 — اسلامی کہانیاں — نیلگوں
  _CardData(
    title:      'اسلامی کہانیاں',
    titleEn:    'Islamic Stories',
    subtitle:   'انبیاء و صحابہ',
    subtitleEn: 'Prophets & Companions',
    kind:       _WatermarkKind.urduWaqiat,
    colorA:     Color(0xFF4338CA),
    colorB:     Color(0xFF818CF8),
  ),
  // 7 — اخلاق — گلابی/گلاب — آخری کارڈ پوری چوڑائی
  _CardData(
    title:      'اخلاق',
    titleEn:    'Morals',
    subtitle:   'اچھے آداب',
    subtitleEn: 'Good Manners',
    kind:       _WatermarkKind.urduAkhlaqiyat,
    colorA:     Color(0xFFBE185D),
    colorB:     Color(0xFFF472B6),
  ),
];

// ─────────────────────────────────────────────────────────────
// گھر کی اسکرین
// ─────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  final String childName;
  final int    avatarIndex;

  const HomeScreen({
    super.key,
    required this.childName,
    required this.avatarIndex,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with LanguageListener<HomeScreen> {
  int _tab             = 0;
  int _progressVersion = 0; // ہر بار ٹیب 1 کھلنے پر بڑھتا ہے

  late String _childName;
  late int    _avatarIndex;

  @override
  void initState() {
    super.initState();
    _childName   = widget.childName;
    _avatarIndex = widget.avatarIndex;
  }

  void _onNameChanged(String n)  => setState(() => _childName   = n);
  void _onAvatarChanged(int idx) => setState(() => _avatarIndex = idx);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,

      body: IndexedStack(
        index: _tab,
        children: [
          _HomeBody(childName: _childName, avatarIndex: _avatarIndex),
          // ValueKey: ٹیب سوئچ پر ProgressScreen rebuild → تازہ اعداد
          ProgressScreen(key: ValueKey(_progressVersion)),
          ProfileScreen(
            childName:       _childName,
            avatarIndex:     _avatarIndex,
            onNameChanged:   _onNameChanged,
            onAvatarChanged: _onAvatarChanged,
          ),
        ],
      ),

      bottomNavigationBar: _navBar(),
    );
  }

  Widget _navBar() {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: Color(0xFFEDECF2), width: 1)),
      ),
      child: BottomNavigationBar(
        currentIndex:        _tab,
        onTap: (i) {
          setState(() {
            if (i == 1 && _tab != 1) _progressVersion++;
            _tab = i;
          });
        },
        backgroundColor:      Colors.transparent,
        elevation:            0,
        type:                 BottomNavigationBarType.fixed,
        selectedItemColor:    AppTheme.purple,
        unselectedItemColor:  AppTheme.textMuted,
        selectedLabelStyle:   const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home_rounded),      label: AppStrings.t('nav_home')),
          BottomNavigationBarItem(icon: const Icon(Icons.bar_chart_rounded), label: AppStrings.t('nav_progress')),
          BottomNavigationBarItem(icon: const Icon(Icons.person_rounded),    label: AppStrings.t('nav_me')),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// گھر کا مواد — StatefulWidget
// سبق سے واپسی پر setState() → ProgressService دوبارہ پڑھتا ہے
// ─────────────────────────────────────────────────────────────
class _HomeBody extends StatefulWidget {
  final String childName;
  final int    avatarIndex;

  const _HomeBody({required this.childName, required this.avatarIndex});

  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<_HomeBody>
    with LanguageListener<_HomeBody> {
  void _refreshStats() {
    if (mounted) setState(() {});
  }

  // آج کی تاریخ — Gregorian + ہجری، ہر build پر تازہ
  // مثال: "Saturday, 28 Jun  •  3 Muharram 1448 AH"
  String get _dateString {
    final now = DateTime.now();
    // Gregorian: weekday + day + month abbreviation (انگریزی)
    final gregorian = DateFormat('EEEE, d MMM', 'en_US').format(now);
    // ہجری: آج کی Gregorian تاریخ سے خودکار تبدیل
    final h = HijriCalendar.now();
    return '$gregorian  •  ${h.hDay} ${h.getLongMonthName()} ${h.hYear} AH';
  }

  @override
  Widget build(BuildContext context) {
    final int     totalStars = ProgressService.instance.getTotalStars();
    final String? lastLesson = ProgressService.instance.getLastOpenedLesson();

    return SafeArea(
      child: Directionality(
        // زبان کے مطابق سمت — اردو RTL، انگریزی LTR
        textDirection: AppStrings.dir,
        child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.defaultPadding, 22,
          AppTheme.defaultPadding, 32,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── سلام قطار ──────────────────────────────────────
            _topRow(totalStars),
            const SizedBox(height: 24),

            // ── 7 زمرہ کارڈز — 2 فی قطار ─────────────────────
            _categoryGrid(context),
            const SizedBox(height: 28),

            // ── رزیومی ─────────────────────────────────────────
            _resumeSection(lastLesson),
          ],
        ),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // اوپر کی قطار: اوتار · نام · ستارے (اصل) · سیٹنگ
  // ──────────────────────────────────────────────────────────
  Widget _topRow(int totalStars) {
    final AvatarOption av = kAvatarOptions[
        widget.avatarIndex.clamp(0, kAvatarOptions.length - 1)];

    return Row(
      children: [
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(
            color:  av.color.withValues(alpha: 0.15),
            shape:  BoxShape.circle,
            border: Border.all(color: av.color.withValues(alpha: 0.40)),
          ),
          child: Icon(av.icon, color: av.color, size: 22),
        ),
        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // سلام — زبان کے مطابق
              Text(
                '${AppStrings.t('greeting_prefix')}${widget.childName}!',
                style: AppTheme.greeting,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              // اصل تاریخ — ہر بار build میں تازہ
              Text(_dateString, style: AppTheme.dateText),
            ],
          ),
        ),

        // ستارے — اصل تعداد
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color:  AppTheme.purple.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.purple.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              const Icon(Icons.star_rounded, color: AppTheme.purple, size: 13),
              const SizedBox(width: 4),
              Text(totalStars.toString(), style: AppTheme.accentMedium),
            ],
          ),
        ),
        const SizedBox(width: 6),

        // زبان بٹن
        const LanguageToggleButton(),
        const SizedBox(width: 6),

        // گیئر آئیکن — ترتیبات کی اسکرین کھولتا ہے
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          ),
          child: const Icon(
              Icons.settings_outlined, color: AppTheme.textMuted, size: 22),
        ),
      ],
    );
  }

  // ──────────────────────────────────────────────────────────
  // 7 زمرہ کارڈ گرڈ
  //  • 2 کارڈ فی قطار
  //  • آخری کارڈ (index 6) پوری چوڑائی — اکیلا
  //  • ہر کارڈ _StaggeredItem میں لپٹا — نرم fade+slide ظہور
  // ──────────────────────────────────────────────────────────
  Widget _categoryGrid(BuildContext ctx) {
    const gap    = 12.0;
    final items  = _kCards;
    final rows   = <Widget>[];

    for (int i = 0; i < items.length; i += 2) {
      final bool isLastSingle = (i + 1 >= items.length); // آخری واحد کارڈ

      rows.add(
        isLastSingle
            // آخری کارڈ پوری چوڑائی
            ? _StaggeredItem(
                index: i,
                child: _categoryCard(ctx, items[i], i),
              )
            // جوڑی
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _StaggeredItem(
                      index: i,
                      child: _categoryCard(ctx, items[i], i),
                    ),
                  ),
                  const SizedBox(width: gap),
                  Expanded(
                    child: _StaggeredItem(
                      index: i + 1,
                      child: _categoryCard(ctx, items[i + 1], i + 1),
                    ),
                  ),
                ],
              ),
      );

      if (i + 2 < items.length) rows.add(const SizedBox(height: gap));
    }

    return Column(children: rows);
  }

  // ──────────────────────────────────────────────────────────
  // ایک زمرہ کارڈ
  //  • 148px اونچا، 20px گول کونے
  //  • colorA→colorB گریڈیئنٹ (topLeft→bottomRight)
  //
  //  Stack تہیں (نیچے سے اوپر):
  //   1. واٹر مارک — اوپر دائیں، دھندلا
  //   2. بائیں سے دائیں سیاہ پردہ — ہلکے کارڈز پر متن کا تضاد بہتر
  //   3. عنوان + ذیلی عنوان — اوپر بائیں (نستعلیق، height:2.0)
  //   4. "جلد آ رہا ہے" badge — اوپر دائیں (صرف غیر دستیاب)
  //   5. تیر / تالہ آئیکن — نیچے دائیں
  // ──────────────────────────────────────────────────────────
  Widget _categoryCard(BuildContext ctx, _CardData card, int idx) {
    return PressableButton(
      pressedScale: 0.96,
      onTap: card.available
          ? _tapAction(ctx, idx)
          : () => _showComingSoon(ctx, card.title),
      child: Container(
        height: 148,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin:  Alignment.topLeft,
            end:    Alignment.bottomRight,
            colors: [card.colorA, card.colorB],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color:      card.colorA.withValues(alpha: 0.35),
              blurRadius: 16,
              offset:     const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [

              // ── 1. واٹر مارک ─────────────────────────────────
              _watermarkPositioned(card.kind),

              // ── 2. بائیں سے دائیں نرم سیاہ پردہ ──────────────
              // ہلکے گریڈیئنٹ (زرد، سبز) پر سفید متن کا تضاد بڑھاتا ہے
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin:  Alignment.centerLeft,
                      end:    Alignment.centerRight,
                      stops:  const [0.0, 0.65],
                      colors: [
                        Colors.black.withValues(alpha: 0.14),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // ── 3. عنوان + ذیلی عنوان — اوپر بائیں ─────────
              // right: 76 — badge (اوپر دائیں) سے ٹکراؤ سے بچاتا ہے
              // right: 14 — دستیاب کارڈ پر badge نہیں، پوری چوڑائی ملتی ہے
              Positioned(
                left:  14,
                top:   10,
                right: card.available ? 14 : 76,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize:       MainAxisSize.min,
                  children: [
                    // عنوان — زبان کے مطابق
                    Text(
                      AppStrings.isUrdu ? card.title : card.titleEn,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppStrings.uiStyle(
                        fontSize:   18,
                        color:      Colors.white,
                        fontWeight: FontWeight.w700,
                        height:     AppStrings.isUrdu ? 2.0 : 1.3,
                      ),
                    ),
                    const SizedBox(height: 2),

                    // ذیلی عنوان — زبان کے مطابق
                    Text(
                      AppStrings.isUrdu ? card.subtitle : card.subtitleEn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppStrings.uiStyle(
                        fontSize:   12,
                        color:      Colors.white.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w500,
                        height:     AppStrings.isUrdu ? 1.8 : 1.3,
                      ),
                    ),
                  ],
                ),
              ),

              // ── 4. "جلد آ رہا ہے" badge — اوپر دائیں ────────
              // عنوان کے مخالف کونے میں — دونوں واضح اور الگ
              if (!card.available)
                Positioned(
                  right: 10, top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color:        Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      AppStrings.t('coming_soon'),
                      style: const TextStyle(
                        color:      Colors.white,
                        fontSize:   9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

              // ── 5. نیچے دائیں: تیر (دستیاب) یا تالہ آئیکن ──
              Positioned(
                right: 12, bottom: 12,
                child: Container(
                  width:  30, height: 30,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    card.available
                        ? Icons.arrow_forward_rounded
                        : Icons.lock_outline_rounded,
                    color: Colors.white,
                    size:  15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // کارڈ 0 (قاعدہ) کا ٹیپ عمل — LessonsScreen کھولنا
  // باقی کارڈز کا عمل _showComingSoon میں
  // ──────────────────────────────────────────────────────────
  VoidCallback _tapAction(BuildContext ctx, int idx) {
    // صرف قاعدہ (index 0) کام کرتا ہے — باقی کبھی اس راستے سے نہیں آئیں گے
    return () async {
      await Navigator.push(
        ctx,
        MaterialPageRoute(builder: (_) => const LessonsScreen()),
      );
      _refreshStats();
    };
  }

  // ──────────────────────────────────────────────────────────
  // "جلد آ رہا ہے" SnackBar — cards 2–7 کے لیے
  // ──────────────────────────────────────────────────────────
  void _showComingSoon(BuildContext ctx, String title) {
    ScaffoldMessenger.of(ctx).clearSnackBars();
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.schedule_rounded,
                color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$title — ${AppStrings.t('coming_soon')}!',
                style: const TextStyle(
                  color:      Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize:   13,
                ),
              ),
            ),
          ],
        ),
        duration:        const Duration(seconds: 2),
        behavior:        SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF374151),
        margin:          const EdgeInsets.fromLTRB(20, 0, 20, 12),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        elevation: 6,
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // رزیومی سیکشن — آخری کھولا ہوا سبق یا "ابھی شروع کریں"
  // ──────────────────────────────────────────────────────────
  Widget _resumeSection(String? lastLessonId) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title: AppStrings.t('resume')),
        const SizedBox(height: 12),

        AppCard(
          child: lastLessonId == null
              ? _noResumeWidget()
              : _resumeCardContent(lastLessonId),
        ),
      ],
    );
  }

  Widget _noResumeWidget() {
    return Row(
      children: [
        Container(
          width: 42, height: 42,
          decoration: BoxDecoration(
            color:        AppTheme.purple.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(11),
          ),
          child: const Icon(Icons.play_circle_outline_rounded,
              color: AppTheme.textMuted, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            AppStrings.t('no_lesson_started'),
            style: AppTheme.label,
          ),
        ),
      ],
    );
  }

  Widget _resumeCardContent(String lessonId) {
    final String title    = ProgressService.instance.getLessonTitle(lessonId);
    final String code     = ProgressService.instance.getLessonCode(lessonId);
    final double progress = ProgressService.instance.getLessonProgress(lessonId);
    final int    stars    = ProgressService.instance.getStarCount(lessonId);
    final bool   done     = ProgressService.instance.isLessonCompleted(lessonId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color:        AppTheme.purple.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('Qaida', style: AppTheme.accentSmall),
            ),
            const Spacer(),
            if (done)
              const Icon(Icons.check_circle_rounded,
                  color: AppTheme.success, size: 18)
            else
              const Icon(Icons.menu_book_rounded,
                  color: AppTheme.purple, size: 20),
          ],
        ),
        const SizedBox(height: 8),

        Text(code, style: AppTheme.label),
        const SizedBox(height: 2),
        Text(
          title,
          style: AppTheme.body.copyWith(fontWeight: FontWeight.w700),
          maxLines:  1,
          overflow:  TextOverflow.ellipsis,
        ),
        const SizedBox(height: 12),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppStrings.t('progress'), style: AppTheme.label),
            Row(
              children: [
                const Icon(Icons.star_rounded,
                    color: Color(0xFFF59E0B), size: 13),
                const SizedBox(width: 3),
                Text('$stars', style: AppTheme.accentMedium),
                const SizedBox(width: 8),
                Text(
                  '${(progress * 100).toInt()}%',
                  style: AppTheme.accentMedium,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value:           progress,
            minHeight:       7,
            backgroundColor: AppTheme.purple.withValues(alpha: 0.12),
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.purple),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// _StaggeredItem — نرم fade+slide ظہور
//
//  ابتداء پر ایک بار چلتا ہے — index * 40ms تاخیر (max 480ms)
//  AnimationController dispose: state کے ساتھ
// ─────────────────────────────────────────────────────────────
class _StaggeredItem extends StatefulWidget {
  final Widget child;
  final int    index;

  const _StaggeredItem({required this.child, required this.index});

  @override
  State<_StaggeredItem> createState() => _StaggeredItemState();
}

class _StaggeredItemState extends State<_StaggeredItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double>   _opacity;
  late final Animation<Offset>   _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 300),
    );
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.10),
      end:   Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));

    // staggered تاخیر — index * 40ms، زیادہ سے زیادہ 480ms
    final delay = (widget.index * 40).clamp(0, 480);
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

// ─────────────────────────────────────────────────────────────
// _watermarkPositioned — ہر _WatermarkKind کے لیے Positioned widget
//
//  Stack میں براہ راست ڈالا جاتا ہے — اوپر دائیں کونے میں
//  opacity: Colors.white.withValues(alpha: 0.13–0.15) — دھندلا
//  کارڈ کا title نیچے ہے — watermark اوپری ~100px میں رہتا ہے
// ─────────────────────────────────────────────────────────────
Positioned _watermarkPositioned(_WatermarkKind kind) {
  const double a = 0.13; // عام opacity
  const Color  w = Colors.white;

  switch (kind) {
    // 1 — قرآنی قاعدہ: دو سطریں عربی حروف — Amiri
    case _WatermarkKind.arabicLetters:
      return Positioned(
        right: -4, top: -6,
        child: Text(
          'ا ب ت\nث ج ح',
          textAlign: TextAlign.center,
          style: GoogleFonts.amiri(
            color:      w.withValues(alpha: a),
            fontSize:   38,
            fontWeight: FontWeight.w700,
            height:     1.35,
          ),
        ),
      );

    // 2 — قرآن مجید: کھلی کتاب (mushaf) آئیکن
    case _WatermarkKind.openBook:
      return Positioned(
        right: -10, top: -8,
        child: Icon(
          Icons.auto_stories_rounded,
          color: w.withValues(alpha: a),
          size:  92,
        ),
      );

    // 3 — نماز: محراب/مصلّٰی کی شکل — CustomPainter (کوئی انسانی شکل نہیں)
    case _WatermarkKind.prayerMat:
      return Positioned(
        right: 4, top: 0,
        child: CustomPaint(
          size: const Size(76, 90),
          painter: _PrayerMatPainter(w.withValues(alpha: 0.15)),
        ),
      );

    // 4 — دعائیں: ہاتھ اٹھائے ہوئے دعا — CustomPainter
    case _WatermarkKind.duaHands:
      return Positioned(
        right: 6, top: -4,
        child: CustomPaint(
          size: const Size(64, 100),
          painter: _DuaHandsPainter(w.withValues(alpha: 0.15)),
        ),
      );

    // 5 — احادیث: لائبریری کتاب آئیکن
    case _WatermarkKind.hadithBook:
      return Positioned(
        right: -10, top: -8,
        child: Icon(
          Icons.library_books_rounded,
          color: w.withValues(alpha: a),
          size:  92,
        ),
      );

    // 6 — اسلامی کہانیاں: اردو "واقعات" متن
    case _WatermarkKind.urduWaqiat:
      return Positioned(
        right: -4, top: 2,
        child: Text(
          'واقعات',
          style: AppTheme.urduStyle(
            fontSize:   40,
            color:      w.withValues(alpha: a),
            fontWeight: FontWeight.w700,
            height:     1.4,
          ),
        ),
      );

    // 7 — اخلاق: اردو "اخلاقیات" متن
    case _WatermarkKind.urduAkhlaqiyat:
      return Positioned(
        right: -4, top: 2,
        child: Text(
          'اخلاقیات',
          style: AppTheme.urduStyle(
            fontSize:   34,
            color:      w.withValues(alpha: a),
            fontWeight: FontWeight.w700,
            height:     1.4,
          ),
        ),
      );
  }
}

// ─────────────────────────────────────────────────────────────
// _PrayerMatPainter — محراب/مصلّٰی کی خاکہ شکل
//
//  باہری محراب (مستطیل + نیم دائرہ اوپر) اور اندرونی محراب
//  — نماز کی چادر کی کلاسیکی علامت، کوئی انسانی شکل نہیں
// ─────────────────────────────────────────────────────────────
class _PrayerMatPainter extends CustomPainter {
  final Color color;
  const _PrayerMatPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color       = color
      ..style       = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap   = StrokeCap.round
      ..strokeJoin  = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // ── باہری شکل: نیچے مستطیل + اوپر نیم بیضوی محراب ──────
    final outer = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.44)
      ..arcToPoint(
        Offset(w, h * 0.44),
        radius:    Radius.elliptical(w / 2, h * 0.44),
        clockwise: false,
      )
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(outer, paint);

    // ── اندرونی محراب (چھوٹی، قبلہ کی سمت) ────────────────
    paint.strokeWidth = 2.5;
    final inner = Path()
      ..moveTo(w * 0.20, h * 0.90)
      ..lineTo(w * 0.20, h * 0.56)
      ..arcToPoint(
        Offset(w * 0.80, h * 0.56),
        radius:    Radius.elliptical(w * 0.30, h * 0.22),
        clockwise: false,
      )
      ..lineTo(w * 0.80, h * 0.90);
    canvas.drawPath(inner, paint);
  }

  @override
  bool shouldRepaint(_PrayerMatPainter old) => old.color != color;
}

// ─────────────────────────────────────────────────────────────
// _DuaHandsPainter — دعا کی شکل: ہاتھ اوپر اٹھائے
//
//  سر (دائرہ) + جسم + دو بازو اوپر اٹھے ہوئے + دو پاؤں
//  — بچوں کے لیے سادہ، خوبصورت اور قابل پہچان
// ─────────────────────────────────────────────────────────────
class _DuaHandsPainter extends CustomPainter {
  final Color color;
  const _DuaHandsPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color       = color
      ..style       = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap   = StrokeCap.round
      ..strokeJoin  = StrokeJoin.round;

    final w  = size.width;
    final h  = size.height;
    final cx = w / 2;

    // سر
    canvas.drawCircle(Offset(cx, h * 0.12), w * 0.095, paint);

    // جسم
    canvas.drawLine(Offset(cx, h * 0.22), Offset(cx, h * 0.61), paint);

    // بایاں بازو — اوپر بائیں اٹھا ہوا
    canvas.drawLine(Offset(cx, h * 0.33), Offset(cx - w * 0.40, h * 0.06), paint);

    // دایاں بازو — اوپر دائیں اٹھا ہوا
    canvas.drawLine(Offset(cx, h * 0.33), Offset(cx + w * 0.40, h * 0.06), paint);

    // بایاں پاؤں
    canvas.drawLine(Offset(cx, h * 0.61), Offset(cx - w * 0.18, h), paint);

    // دایاں پاؤں
    canvas.drawLine(Offset(cx, h * 0.61), Offset(cx + w * 0.18, h), paint);
  }

  @override
  bool shouldRepaint(_DuaHandsPainter old) => old.color != color;
}
