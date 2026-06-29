// ============================================================
//  ProgressService — پیش رفت محفوظ کرنے کا نظام
//
//  SharedPreferences پر مبنی سنگلٹن — فون پر مقامی محفوظ
//  بیک اینڈ کی ضرورت نہیں
//
//  محفوظ شدہ چابیاں — سبق پیش رفت:
//   progress_resume_<id>        → int     آخری حرف index (رزیومی)
//   progress_done_<id>          → String  مکمل حروف — comma-separated ints
//   progress_total_<id>         → int     سبق میں کل حروف
//   meta_code_<id>              → String  "قاعدہ-01"
//   meta_title_<id>             → String  سبق کا عنوان
//   progress_completed          → String  مکمل سبق IDs — comma-separated
//   progress_stars_total        → int     کل ستارے
//   progress_total_lessons      → int     کل اسباق (LessonsScreen سے)
//   progress_last_lesson        → String  آخری کھولا ہوا سبق ID
//
//  محفوظ شدہ چابیاں — گیمیفیکیشن (سلسلہ + بیجز):
//   gamification_streak         → int     موجودہ روزانہ سلسلہ
//   gamification_best_streak    → int     بہترین سلسلہ (اب تک)
//   gamification_last_active    → String  آخری سرگرمی کی تاریخ 'yyyy-MM-dd'
//   gamification_takhti_opened  → bool    تختی کبھی کھلی؟
// ============================================================

import 'package:shared_preferences/shared_preferences.dart';

class ProgressService {
  // سنگلٹن — پوری ایپ میں ایک ہی مثال
  static final ProgressService instance = ProgressService._();
  ProgressService._();

  SharedPreferences? _prefs;

  // ── ابتداء — main() میں ایک بار await کریں ─────────────────
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ─────────────────────────────────────────────────────────
  // چابیاں — Storage Keys
  // ─────────────────────────────────────────────────────────

  String _kResume(String id)    => 'progress_resume_$id';
  String _kDone(String id)      => 'progress_done_$id';
  String _kTotal(String id)     => 'progress_total_$id';
  String _kMetaCode(String id)  => 'meta_code_$id';
  String _kMetaTitle(String id) => 'meta_title_$id';

  static const _kCompleted     = 'progress_completed';
  static const _kStarsTotal    = 'progress_stars_total';
  static const _kTotalLessons  = 'progress_total_lessons';
  static const _kLastLesson    = 'progress_last_lesson';

  // ── گیمیفیکیشن چابیاں ──────────────────────────────────
  static const _kStreak        = 'gamification_streak';
  static const _kBestStreak    = 'gamification_best_streak';
  static const _kLastActive    = 'gamification_last_active';   // 'yyyy-MM-dd'
  static const _kTakhtiOpened  = 'gamification_takhti_opened';

  // ─────────────────────────────────────────────────────────
  // سبق کا میٹا ڈیٹا محفوظ کرنا — سبق کھلنے پر
  // ─────────────────────────────────────────────────────────

  Future<void> saveLessonMeta(
      String lessonId, String code, String title) async {
    await _prefs?.setString(_kMetaCode(lessonId),  code);
    await _prefs?.setString(_kMetaTitle(lessonId), title);
    await _prefs?.setString(_kLastLesson, lessonId);
    // سبق کھلنا = سرگرمی — روزانہ سلسلہ اپ ڈیٹ کریں
    await markActivity();
  }

  String getLessonCode(String lessonId) =>
      _prefs?.getString(_kMetaCode(lessonId)) ?? lessonId;

  String getLessonTitle(String lessonId) =>
      _prefs?.getString(_kMetaTitle(lessonId)) ?? lessonId;

  // ─────────────────────────────────────────────────────────
  // آخری کھولا ہوا سبق
  // ─────────────────────────────────────────────────────────

  String? getLastOpenedLesson() =>
      _prefs?.getString(_kLastLesson);

  // ─────────────────────────────────────────────────────────
  // رزیومی index — سبق میں آخری مقام
  // ─────────────────────────────────────────────────────────

  int getResumeIndex(String lessonId) =>
      _prefs?.getInt(_kResume(lessonId)) ?? 0;

  Future<void> saveResumeIndex(String lessonId, int index) async =>
      await _prefs?.setInt(_kResume(lessonId), index);

  // ─────────────────────────────────────────────────────────
  // کل حروف — سبق لوڈ ہونے پر محفوظ
  // ─────────────────────────────────────────────────────────

  int? getTotalLetters(String lessonId) =>
      _prefs?.getInt(_kTotal(lessonId));

  Future<void> saveTotalLetters(String lessonId, int total) async =>
      await _prefs?.setInt(_kTotal(lessonId), total);

  // ─────────────────────────────────────────────────────────
  // مکمل حروف — کون سے index مکمل ہو چکے
  // ─────────────────────────────────────────────────────────

  Set<int> getDoneLetters(String lessonId) {
    final raw = _prefs?.getString(_kDone(lessonId)) ?? '';
    if (raw.isEmpty) return {};
    return raw.split(',')
        .map(int.tryParse)
        .whereType<int>()
        .toSet();
  }

  // ─────────────────────────────────────────────────────────
  // حرف مکمل کرنا — ستارہ دینا
  //
  // واپس: true  = نیا ستارہ ملا
  //        false = پہلے سے مکمل تھا (ستارہ نہیں)
  // ─────────────────────────────────────────────────────────

  Future<bool> markLetterDone(
      String lessonId, int index, int totalLetters) async {
    final done = getDoneLetters(lessonId);
    if (done.contains(index)) return false; // پہلے سے مکمل

    done.add(index);
    await _prefs?.setString(_kDone(lessonId), done.join(','));

    // مجموعی ستاروں میں اضافہ
    await _prefs?.setInt(_kStarsTotal, getTotalStars() + 1);

    // نوٹ: سبق اب کوئز کے بعد مکمل ہوتا ہے — markLessonCompleted الگ کہا جاتا ہے
    return true; // نیا ستارہ
  }

  // ─────────────────────────────────────────────────────────
  // سبق کتنا مکمل ہوا — 0.0–1.0
  // ─────────────────────────────────────────────────────────

  double getLessonProgress(String lessonId) {
    final total = getTotalLetters(lessonId);
    if (total == null || total == 0) return 0;
    return (getDoneLetters(lessonId).length / total).clamp(0.0, 1.0);
  }

  // کمائے ہوئے ستارے (= مکمل حروف کی تعداد)
  int getStarCount(String lessonId) =>
      getDoneLetters(lessonId).length;

  // سبق شروع ہوا ہے؟
  bool isLessonStarted(String lessonId) {
    if (getResumeIndex(lessonId) > 0) return true;
    return getDoneLetters(lessonId).isNotEmpty;
  }

  // ─────────────────────────────────────────────────────────
  // مکمل اسباق
  // ─────────────────────────────────────────────────────────

  Set<String> getCompletedLessons() {
    final raw = _prefs?.getString(_kCompleted) ?? '';
    if (raw.isEmpty) return {};
    return raw.split(',').where((s) => s.isNotEmpty).toSet();
  }

  bool isLessonCompleted(String lessonId) =>
      getCompletedLessons().contains(lessonId);

  // کوئز کے بعد LessonCompleteScreen سے کہا جاتا ہے
  Future<void> markLessonCompleted(String lessonId) async {
    final set = getCompletedLessons()..add(lessonId);
    await _prefs?.setString(_kCompleted, set.join(','));
  }

  // ─────────────────────────────────────────────────────────
  // مجموعی اعداد و شمار
  // ─────────────────────────────────────────────────────────

  int getTotalStars()     => _prefs?.getInt(_kStarsTotal) ?? 0;
  int getCompletedCount() => getCompletedLessons().length;
  int getTotalLessons()   => _prefs?.getInt(_kTotalLessons) ?? 0;

  Future<void> saveTotalLessons(int total) async =>
      await _prefs?.setInt(_kTotalLessons, total);

  // ─────────────────────────────────────────────────────────
  // درجہ بندی — 0–3 ستارے (پیش رفت اسکرین کے ریکنٹ ٹائلز کے لیے)
  // مکمل سبق ہمیشہ 3 ستارے پاتا ہے
  // ─────────────────────────────────────────────────────────

  int getLessonRating(String lessonId) {
    final p = getLessonProgress(lessonId);
    if (p <= 0)   return 0;
    if (p < 0.50) return 1;
    if (p < 0.80) return 2;
    return 3;
  }

  // ─────────────────────────────────────────────────────────
  // گیمیفیکیشن — سلسلہ (Streak)
  // ─────────────────────────────────────────────────────────

  /// موجودہ روزانہ سلسلہ — کتنے مسلسل دن سرگرمی ہوئی
  int getCurrentStreak() => _prefs?.getInt(_kStreak) ?? 0;

  /// بہترین سلسلہ — اب تک کا ریکارڈ
  int getBestStreak()    => _prefs?.getInt(_kBestStreak) ?? 0;

  /// کیا تختی کبھی کھلی؟
  bool isTakhtiOpened()  => _prefs?.getBool(_kTakhtiOpened) ?? false;

  /// تختی کھلنے کا نشان — پہلی بار ہی محفوظ ہوتا ہے
  Future<void> markTakhtiOpened() async {
    if (isTakhtiOpened()) return; // پہلے سے محفوظ ہے
    await _prefs?.setBool(_kTakhtiOpened, true);
  }

  /// سرگرمی کا نشان — سبق کھلنے پر کہا جاتا ہے
  ///
  /// منطق:
  ///  • آج پہلی بار → date محفوظ، سلسلہ چیک
  ///  • کل سے مسلسل (diff == 1) → سلسلہ += 1
  ///  • فرق >= 2 دن → سلسلہ = 1 (دوبارہ شروع)
  ///  • اسی دن دوبارہ → کچھ نہیں کرتا
  Future<void> markActivity() async {
    final now      = DateTime.now();
    // 'yyyy-MM-dd' فارمیٹ — مقابلے کے لیے
    final todayStr = '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2,  '0')}';

    final lastActive = _prefs?.getString(_kLastActive) ?? '';
    if (lastActive == todayStr) return; // آج پہلے سے گنا جا چکا

    int streak = getCurrentStreak();

    if (lastActive.isNotEmpty) {
      final lastDate = DateTime.parse(lastActive);
      // صرف date کا فرق — وقت کو نظر انداز کرنا ضروری ہے
      final today0   = DateTime(now.year, now.month, now.day);
      final last0    = DateTime(lastDate.year, lastDate.month, lastDate.day);
      final diff     = today0.difference(last0).inDays;

      if (diff == 1) {
        streak += 1; // مسلسل اگلا دن — سلسلہ جاری
      } else {
        streak = 1;  // فرق >= 2 — سلسلہ ٹوٹا، دوبارہ شروع
      }
    } else {
      streak = 1;    // پہلی کبھی سرگرمی
    }

    await _prefs?.setInt(_kStreak,     streak);
    await _prefs?.setString(_kLastActive, todayStr);

    // بہترین سلسلہ اپ ڈیٹ
    if (streak > getBestStreak()) {
      await _prefs?.setInt(_kBestStreak, streak);
    }
  }
}
