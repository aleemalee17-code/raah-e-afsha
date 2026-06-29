// ============================================================
//  AppStrings — زبان کی لغت
//
//  تمام UI متن یہاں موجود ہے — اردو + انگریزی
//
//  استعمال:
//    AppStrings.t('key')         → موجودہ زبان کے مطابق متن
//    AppStrings.isUrdu           → bool
//    AppStrings.dir              → TextDirection (rtl / ltr)
//    AppStrings.align            → TextAlign (right / left)
//    AppStrings.uiStyle(...)     → Nastaliq یا Roboto TextStyle
//
//  عربی حروف کے لیے ہمیشہ AppTheme.arabicStyle() استعمال کریں
// ============================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_theme.dart';
import 'language_service.dart';

class AppStrings {
  AppStrings._(); // نمونہ نہ بنائیں — سب کچھ static

  // ── موجودہ حالت ─────────────────────────────────────────────
  static bool get isUrdu => LanguageService.instance.isUrdu;

  // ── متن کی سمت ──────────────────────────────────────────────
  // اردو: RTL | انگریزی: LTR
  static TextDirection get dir =>
      isUrdu ? TextDirection.rtl : TextDirection.ltr;

  // ── متن کی سطح بندی ─────────────────────────────────────────
  static TextAlign get align =>
      isUrdu ? TextAlign.right : TextAlign.left;

  // ── UI متن کا اسلوب ─────────────────────────────────────────
  // اردو: نستعلیق | انگریزی: Roboto (مادری فونٹ)
  static TextStyle uiStyle({
    double fontSize        = 15,
    Color?  color,
    FontWeight fontWeight  = FontWeight.w400,
    double? height,
  }) {
    if (isUrdu) {
      return AppTheme.urduStyle(
        fontSize:   fontSize,
        color:      color ?? AppTheme.textDark,
        fontWeight: fontWeight,
        height:     height ?? 2.0,
      );
    }
    // انگریزی: صاف سادہ فونٹ
    return GoogleFonts.nunito(
      fontSize:   fontSize,
      color:      color ?? AppTheme.textDark,
      fontWeight: fontWeight,
      height:     height ?? 1.4,
    );
  }

  // ── کلید سے متن حاصل کریں ───────────────────────────────────
  static String t(String key) {
    final entry = _table[key];
    if (entry == null) return key; // کلید نہ ملی — کلید ہی دکھائیں
    return entry[isUrdu ? 'ur' : 'en'] ?? key;
  }

  // ── تمام UI متن کی لغت ──────────────────────────────────────
  // ترکیب: 'کلید': {'ur': 'اردو متن', 'en': 'English text'}
  static const Map<String, Map<String, String>> _table = {

    // ── نیچے کا نیوی گیشن بار ──────────────────────────────────
    'nav_home':     {'ur': 'گھر',        'en': 'Home'},
    'nav_progress': {'ur': 'پیش رفت',    'en': 'Progress'},
    'nav_me':       {'ur': 'میں',        'en': 'Me'},

    // ── سلام / گریٹنگ ──────────────────────────────────────────
    'greeting_prefix': {'ur': 'السلام علیکم، ', 'en': 'Assalamu Alaikum, '},

    // ── مشترک بٹن ───────────────────────────────────────────────
    'listen':         {'ur': 'سنیں',             'en': 'Listen'},
    'speak_now':      {'ur': 'اب آپ بولیں',      'en': 'Speak Now'},
    'takhti':         {'ur': 'تختی',              'en': 'Board'},
    'quiz':           {'ur': 'کوئز',              'en': 'Quiz'},
    'start_lesson':   {'ur': 'سبق شروع کریں',    'en': 'Start Lesson'},
    'retry':          {'ur': 'دوبارہ کوشش کریں', 'en': 'Try Again'},
    'retry_short':    {'ur': 'دوبارہ کوشش',      'en': 'Try Again'},
    'back':           {'ur': 'واپس',              'en': 'Back'},
    'coming_soon':    {'ur': 'جلد آ رہا ہے',     'en': 'Coming Soon'},
    'start_now':      {'ur': 'ابھی شروع کریں',   'en': 'Start Now'},
    'continue_btn':   {'ur': 'جاری رکھیں',       'en': 'Continue'},
    'start_btn':      {'ur': 'شروع کریں',         'en': 'Start'},
    'start_chip':     {'ur': 'شروع',              'en': 'Start'},
    'completed_chip': {'ur': 'مکمل',              'en': 'Done'},

    // ── گھر کی اسکرین ───────────────────────────────────────────
    'continue_learning': {'ur': 'سیکھنا جاری رکھیں', 'en': 'Continue Learning'},
    'last_lesson':       {'ur': 'آخری سبق:',          'en': 'Last Lesson:'},
    'resume':            {'ur': 'جاری رکھیں',         'en': 'Resume'},

    // ── کیٹگری کارڈز کے عنوانات ─────────────────────────────────
    'card_qaida':         {'ur': 'قرآنی قاعدہ',        'en': 'Quranic Qaida'},
    'card_qaida_sub':     {'ur': 'حروف سے تجوید تک',   'en': 'Letters to Tajweed'},
    'card_quran':         {'ur': 'قرآن مجید',           'en': 'Holy Quran'},
    'card_quran_sub':     {'ur': 'قرآن پڑھنا سیکھیں',  'en': 'Learn to Read Quran'},
    'card_namaz':         {'ur': 'نماز',                'en': 'Salah'},
    'card_namaz_sub':     {'ur': 'نماز سیکھیں',         'en': 'Learn Salah'},
    'card_duas':          {'ur': 'دعائیں',              'en': "Du'as"},
    'card_duas_sub':      {'ur': 'روزمرہ کی دعائیں',   'en': 'Daily Supplications'},
    'card_hadith':        {'ur': 'احادیث',              'en': 'Hadith'},
    'card_hadith_sub':    {'ur': 'نبی ﷺ کے فرمان',     'en': "Prophet's ﷺ Sayings"},
    'card_stories':       {'ur': 'اسلامی کہانیاں',     'en': 'Islamic Stories'},
    'card_stories_sub':   {'ur': 'انبیاء و صحابہ',     'en': 'Prophets & Companions'},
    'card_akhlaq':        {'ur': 'اخلاق',               'en': 'Morals'},
    'card_akhlaq_sub':    {'ur': 'اچھے آداب',           'en': 'Good Manners'},

    // ── اسباق کی فہرست ──────────────────────────────────────────
    'qaida_title':        {'ur': 'قرآنی قاعدہ',          'en': 'Quranic Qaida'},
    'today_lesson':       {'ur': 'آج کا سبق',             'en': "Today's Lesson"},
    'completed_lesson':   {'ur': 'مکمل سبق',              'en': 'Completed'},
    'overall_progress':   {'ur': 'مجموعی پیش رفت',       'en': 'Overall Progress'},
    'all_lessons':        {'ur': 'تمام اسباق',            'en': 'All Lessons'},
    'lessons_done':       {'ur': 'اسباق مکمل',            'en': 'lessons done'},
    'loading':            {'ur': 'اسباق لوڈ ہو رہے ہیں…', 'en': 'Loading lessons…'},
    'lessons_not_found':  {'ur': 'اسباق نہ مل سکے',      'en': 'Lessons Not Found'},
    'check_internet':     {
      'ur': 'براہ کرم اپنا انٹرنیٹ چیک کریں\nاور دوبارہ کوشش کریں',
      'en': 'Please check your internet\nand try again',
    },
    're_read':            {'ur': 'دوبارہ پڑھیں',  'en': 'Read Again'},
    'lesson_code_prefix': {'ur': 'سبق ',           'en': 'Lesson '},

    // ── سبق کی قسم کے نام ───────────────────────────────────────
    'type_huroof':   {'ur': 'حروف',   'en': 'Letters'},
    'type_harakat':  {'ur': 'حرکات',  'en': 'Vowels'},
    'type_madd':     {'ur': 'مدہ',    'en': 'Madd'},
    'type_sukoon':   {'ur': 'سکون',   'en': 'Sukoon'},
    'type_tashdeed': {'ur': 'تشدید',  'en': 'Tashdeed'},
    'type_leen':     {'ur': 'لین',    'en': 'Leen'},
    'type_tajweed':  {'ur': 'تجوید',  'en': 'Tajweed'},
    'type_joray':    {'ur': 'جوڑ',    'en': 'Joined'},
    'type_khaas':    {'ur': 'خاص',    'en': 'Special'},

    // ── سبق کی تفصیل ────────────────────────────────────────────
    'loading_lesson':    {'ur': 'سبق لوڈ ہو رہا ہے…',   'en': 'Loading lesson…'},
    'teacher_guidance':  {'ur': 'استاد کی ہدایت',        'en': "Teacher's Guidance"},
    'star_earned':       {'ur': 'شاباش! ایک ستارہ ملا',  'en': 'Well done! Star earned!'},
    'lesson_load_error': {'ur': 'سبق لوڈ نہ ہو سکا',    'en': 'Lesson could not load'},
    'please_retry':      {'ur': 'براہ کرم دوبارہ کوشش کریں',
                          'en': 'Please try again'},

    // ── تختی ────────────────────────────────────────────────────
    'takhti_screen':   {'ur': 'تختی',    'en': 'Board'},
    'letters_label':   {'ur': 'حروف',    'en': 'letters'},

    // ── پیش رفت ─────────────────────────────────────────────────
    'my_progress':        {'ur': 'میری پیش رفت',          'en': 'My Progress'},
    'stars':              {'ur': 'ستارے',                  'en': 'Stars'},
    'day_streak':         {'ur': 'دن کا سلسلہ',           'en': 'Day Streak'},
    'completed_lessons':  {'ur': 'مکمل اسباق',            'en': 'Completed'},
    'start_streak':       {'ur': 'سلسلہ شروع کریں!',     'en': 'Start your streak!'},
    'days_streak_label':  {'ur': 'دن کا سلسلہ',           'en': 'day streak'},
    'best_streak':        {'ur': 'بہترین سلسلہ:',         'en': 'Best:'},
    'noorani_qaida':      {'ur': 'نورانی قاعدہ',          'en': 'Noorani Qaida'},
    'percent_done':       {'ur': 'مکمل ہو گیا',           'en': 'done'},
    'recent_lessons':     {'ur': 'حالیہ اسباق',           'en': 'Recent Lessons'},
    'no_lessons_yet':     {
      'ur': 'ابھی تک کوئی سبق مکمل نہیں ہوا — شروع کریں!',
      'en': 'No lessons completed yet — start now!',
    },
    'badges_section':   {'ur': 'انعامات و بیجز',  'en': 'Badges & Rewards'},
    'parent_report':    {
      'ur': 'والدین کو روزانہ رپورٹ بھیجی جاتی ہے',
      'en': 'A daily report is sent to parents',
    },

    // ── بیجز کے نام اور تفصیل ────────────────────────────────────
    'badge_first_step':        {'ur': 'پہلا قدم',           'en': 'First Step'},
    'badge_first_step_desc':   {'ur': 'پہلا سبق مکمل کیا!', 'en': 'Completed first lesson!'},
    'badge_first_step_cond':   {'ur': 'پہلا سبق مکمل کریں', 'en': 'Complete first lesson'},
    'badge_star_coll':         {'ur': 'ستارہ جمع کار',      'en': 'Star Collector'},
    'badge_star_coll_desc':    {'ur': '10 ستارے جمع کیے!',  'en': 'Collected 10 stars!'},
    'badge_star_coll_cond':    {'ur': '10 ستارے جمع کریں',  'en': 'Collect 10 stars'},
    'badge_shining':           {'ur': 'چمکتا ستارہ',        'en': 'Shining Star'},
    'badge_shining_desc':      {'ur': '25 ستارے جمع کیے!',  'en': 'Collected 25 stars!'},
    'badge_shining_cond':      {'ur': '25 ستارے جمع کریں',  'en': 'Collect 25 stars'},
    'badge_takhti':            {'ur': 'تختی کا دوست',       'en': 'Board Friend'},
    'badge_takhti_desc':       {'ur': 'تختی کی سیر کی!',    'en': 'Explored the board!'},
    'badge_takhti_cond':       {'ur': 'تختی ایک بار کھولیں', 'en': 'Open the board once'},
    'badge_streak3':           {'ur': 'تین دن کا سلسلہ',    'en': '3-Day Streak'},
    'badge_streak3_desc':      {'ur': '3 دن مسلسل سیکھا!',  'en': 'Learnt 3 days in a row!'},
    'badge_streak3_cond':      {'ur': '3 دن مسلسل سیکھیں',  'en': 'Learn 3 days in a row'},
    'badge_streak7':           {'ur': 'سات دن کا سلسلہ',    'en': '7-Day Streak'},
    'badge_streak7_desc':      {'ur': '7 دن مسلسل سیکھا!',  'en': 'Learnt 7 days in a row!'},
    'badge_streak7_cond':      {'ur': '7 دن مسلسل سیکھیں',  'en': 'Learn 7 days in a row'},
    'badge_student':           {'ur': 'قاعدہ کا طالبِ علم', 'en': 'Qaida Student'},
    'badge_student_desc':      {'ur': '5 اسباق مکمل کیے!',  'en': 'Completed 5 lessons!'},
    'badge_student_cond':      {'ur': '5 اسباق مکمل کریں',  'en': 'Complete 5 lessons'},

    // ── مشترک ─────────────────────────────────────────────────────
    'progress':          {'ur': 'پیش رفت',       'en': 'Progress'},
    'no_lesson_started': {
      'ur': 'ابھی تک کوئی سبق شروع نہیں ہوا',
      'en': 'No lesson started yet',
    },

    // ── کوئز ────────────────────────────────────────────────────
    'quiz_screen_title':  {'ur': 'کوئز',            'en': 'Quiz'},
    'question_label':     {'ur': 'سوال',            'en': 'Question'},
    'what_is_name':       {
      'ur': 'اس حرف کا نام کیا ہے؟',
      'en': 'What is the name of this letter?',
    },
    'which_letter':       {
      'ur': 'یہ کون سا حرف ہے؟',
      'en': 'Which letter is this?',
    },
    'score':              {'ur': 'آپ کا اسکور:',  'en': 'Your Score:'},
    'quiz_no_letters':    {
      'ur': 'اس سبق میں کوئز کے لیے حروف نہیں ملے',
      'en': 'No quiz letters found in this lesson',
    },
    'quiz_good_result':   {
      'ur': 'بہت اچھے! تھوڑی اور مشق کریں۔',
      'en': 'Well done! A little more practice.',
    },
    'quiz_keep_trying':   {
      'ur': 'کوئی بات نہیں — دوبارہ کوشش کریں!',
      'en': "No worries — try again!",
    },
    'perfect_msg':        {
      'ur': 'شاباش! آپ نے سب صحیح جوابات دیے!',
      'en': 'Excellent! You got them all right!',
    },
    'good_msg': {
      'ur': 'بہت اچھے! آگے بڑھتے رہیں!',
      'en': 'Well done! Keep going!',
    },
    'try_msg': {
      'ur': 'محنت جاری رکھیں — آپ کامیاب ہوں گے!',
      'en': 'Keep trying — you will succeed!',
    },

    // ── سبق مکمل ────────────────────────────────────────────────
    'lesson_complete':        {'ur': 'سبق مکمل!',       'en': 'Lesson Complete!'},
    'lesson_complete_appbar': {'ur': 'سبق مکمل',        'en': 'Lesson Complete'},
    'quiz_score_label':       {'ur': 'کوئز اسکور:',     'en': 'Quiz Score:'},
    'stars_earned':           {'ur': 'ستارے کمائے',     'en': 'stars earned'},
    'lessons_list':           {'ur': 'اسباق کی فہرست',  'en': 'Lesson List'},
    'next_lesson':            {'ur': 'اگلا سبق',        'en': 'Next Lesson'},

    // ── ترتیبات ──────────────────────────────────────────────────
    'settings':        {'ur': 'ترتیبات',            'en': 'Settings'},
    'reminders':       {'ur': 'یاد دہانیاں',        'en': 'Reminders'},
    'daily_reminder':  {'ur': 'روزانہ یاد دہانی',   'en': 'Daily Reminder'},
    'reminder_desc':   {
      'ur': 'ہر روز مقررہ وقت پر یاد دلائے گی',
      'en': 'Reminds you every day at the set time',
    },
    'select_time':    {'ur': 'وقت منتخب کریں',  'en': 'Select Time'},
    'app_name':       {'ur': 'راہِ افشاں',       'en': 'Raah-e-Afshan'},
    'version':        {'ur': 'ورژن 1.0.0',       'en': 'Version 1.0.0'},

    // ── زبان کا بٹن ─────────────────────────────────────────────
    // یہ LanguageToggleButton میں براہ راست استعمال ہوتا ہے
    'lang_switch_to_en': {'ur': 'EN',    'en': 'EN'},
    'lang_switch_to_ur': {'ur': 'اردو',  'en': 'اردو'},
  };
}
