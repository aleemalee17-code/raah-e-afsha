// ============================================================
//  Progress Screen — میری پیش رفت / My Progress
//  HomeScreen کے IndexedStack میں ٹیب کے طور پر چلتی ہے
//
//  • StatefulWidget — LanguageListener مکسن سے زبان بدلنے پر rebuild
//  • تمام اعداد ProgressService سے پڑھتا ہے
//  • HomeScreen tab سوئچ پر ValueKey refresh استعمال ہوتا ہے
// ============================================================

import 'package:flutter/material.dart';
import 'app_strings.dart';
import 'app_theme.dart';
import 'language_service.dart';
import 'progress_service.dart';
import 'widgets/language_toggle_button.dart';

// ─────────────────────────────────────────────────────────────
// _StatInfo — چھوٹے اسٹیٹ کارڈ کا ڈیٹا ماڈل
// ─────────────────────────────────────────────────────────────
class _StatInfo {
  final IconData icon;
  final Color    iconColor;
  final String   value;
  final String   label;
  const _StatInfo({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });
}

// ─────────────────────────────────────────────────────────────
// _BadgeData — ایک بیج کا مکمل ڈیٹا
// ─────────────────────────────────────────────────────────────
class _BadgeData {
  final String emoji;
  final String name;
  final String description;
  final String condition;
  final Color  color;
  final bool   earned;

  const _BadgeData({
    required this.emoji,
    required this.name,
    required this.description,
    required this.condition,
    required this.color,
    required this.earned,
  });
}

// ─────────────────────────────────────────────────────────────
// پیش رفت اسکرین — StatefulWidget
// LanguageListener: زبان بدلنے پر تمام متن تازہ ہوتا ہے
// ─────────────────────────────────────────────────────────────
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen>
    with LanguageListener<ProgressScreen> {

  @override
  Widget build(BuildContext context) {
    // ── synchronous reads — تمام ProgressService cache میں ہے ──
    final int    totalStars   = ProgressService.instance.getTotalStars();
    final int    completed    = ProgressService.instance.getCompletedCount();
    final int    total        = ProgressService.instance.getTotalLessons();
    final double pct          = total > 0
        ? (completed / total).clamp(0.0, 1.0)
        : 0.0;
    final List<String> completedIds =
        ProgressService.instance.getCompletedLessons().toList();
    final int  currentStreak = ProgressService.instance.getCurrentStreak();
    final int  bestStreak    = ProgressService.instance.getBestStreak();
    final bool takhtiOpened  = ProgressService.instance.isTakhtiOpened();

    // 7 بیجز — شرط چیک ہوتی ہے، earned سیٹ ہوتا ہے
    final List<_BadgeData> badges = _buildBadges(
      totalStars:     totalStars,
      completedCount: completed,
      currentStreak:  currentStreak,
      takhtiOpened:   takhtiOpened,
    );

    return SafeArea(
      child: Directionality(
        // زبان کے مطابق سمت
        textDirection: AppStrings.dir,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.defaultPadding, 22,
            AppTheme.defaultPadding, 30,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              // ── 1. صفحے کا عنوان + زبان بٹن ──────────────
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.t('my_progress'),
                      style: AppStrings.uiStyle(
                        fontSize:   24,
                        fontWeight: FontWeight.w800,
                        color:      AppTheme.textDark,
                        height:     1.3,
                      ),
                    ),
                  ),
                  // زبان بٹن — پیش رفت اسکرین میں AppBar نہیں
                  const LanguageToggleButton(),
                ],
              ),
              const SizedBox(height: 22),

              // ── 2. تین چھوٹے اسٹیٹ کارڈ ──────────────────
              _statRow(totalStars, completed, currentStreak),
              const SizedBox(height: 16),

              // ── 3. روزانہ سلسلہ کارڈ ──────────────────────
              _streakCard(currentStreak, bestStreak),
              const SizedBox(height: 18),

              // ── 4. مجموعی پیش رفت ─────────────────────────
              _overallCard(completed, total, pct),
              const SizedBox(height: 22),

              // ── 5. حالیہ مکمل اسباق ───────────────────────
              _recentSection(completedIds),
              const SizedBox(height: 22),

              // ── 6. انعامات و بیجز ─────────────────────────
              _badgesSection(badges),
              const SizedBox(height: 18),

              // ── 7. والدین کو رپورٹ ────────────────────────
              _parentInfoCard(),
            ],
          ),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // تین چھوٹے اسٹیٹ کارڈ — ستارے · سلسلہ · مکمل اسباق
  // ──────────────────────────────────────────────────────────
  Widget _statRow(int totalStars, int completed, int currentStreak) {
    final stats = [
      _StatInfo(
        icon:      Icons.star_rounded,
        iconColor: const Color(0xFFF59E0B),
        value:     totalStars.toString(),
        label:     AppStrings.t('stars'),
      ),
      _StatInfo(
        icon:      Icons.local_fire_department_rounded,
        iconColor: const Color(0xFFE8603C),
        value:     currentStreak.toString(),
        label:     AppStrings.t('day_streak'),
      ),
      _StatInfo(
        icon:      Icons.check_circle_rounded,
        iconColor: AppTheme.success,
        value:     completed.toString(),
        label:     AppStrings.t('completed_lessons'),
      ),
    ];

    return Row(
      children: stats
          .asMap()
          .entries
          .map((e) => Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left:  e.key == 0 ? 0 : 5,
                    right: e.key == stats.length - 1 ? 0 : 5,
                  ),
                  child: _statCard(e.value),
                ),
              ))
          .toList(),
    );
  }

  Widget _statCard(_StatInfo s) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color:        AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: const [
          BoxShadow(color: Color(0x0D000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: s.iconColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(s.icon, color: s.iconColor, size: 18),
          ),
          const SizedBox(height: 8),
          Text(
            s.value,
            style: const TextStyle(
              color: AppTheme.textDark, fontSize: 20,
              fontWeight: FontWeight.w800, height: 1.1,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            s.label,
            textAlign: TextAlign.center,
            style: AppStrings.uiStyle(fontSize: 10, color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // روزانہ سلسلہ کارڈ — نارنجی گریڈیئنٹ
  // ──────────────────────────────────────────────────────────
  Widget _streakCard(int current, int best) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE8603C), Color(0xFFF4934A)],
          begin:  Alignment.topLeft,
          end:    Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: [
          BoxShadow(
            color:      const Color(0xFFE8603C).withValues(alpha: 0.28),
            blurRadius: 12,
            offset:     const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // 🔥 دائرہ
          Container(
            width: 50, height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text('🔥', style: TextStyle(fontSize: 26)),
            ),
          ),
          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  current == 0
                      ? AppStrings.t('start_streak')
                      : '$current ${AppStrings.t('days_streak_label')}',
                  style: const TextStyle(
                    color:      Colors.white,
                    fontSize:   18,
                    fontWeight: FontWeight.w800,
                    height:     1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${AppStrings.t('best_streak')} $best',
                  style: TextStyle(
                    color:    Colors.white.withValues(alpha: 0.80),
                    fontSize: 12,
                    height:   1.2,
                  ),
                ),
              ],
            ),
          ),

          // موجودہ سلسلہ — بڑا نمبر بکس
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color:        Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$current',
              style: const TextStyle(
                color:      Colors.white,
                fontSize:   28,
                fontWeight: FontWeight.w900,
                height:     1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // مجموعی پیش رفت کارڈ
  // ──────────────────────────────────────────────────────────
  Widget _overallCard(int completed, int total, double pct) {
    final String subtitle = total > 0
        ? '$completed / $total ${AppStrings.t('lessons_done')}'
        : AppStrings.t('loading');
    final String pctText  = total > 0 ? '${(pct * 100).toInt()}%' : '–';

    return Container(
      padding: const EdgeInsets.all(AppTheme.defaultPadding),
      decoration: BoxDecoration(
        color:        AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: const [
          BoxShadow(color: Color(0x0D000000), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color:        AppTheme.purple.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(Icons.trending_up_rounded,
                    color: AppTheme.purple, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.t('overall_progress'),
                      style: AppStrings.uiStyle(
                          fontSize: 15, fontWeight: FontWeight.w600,
                          color: AppTheme.textDark),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppStrings.uiStyle(
                          fontSize: 12, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              Text(
                pctText,
                style: const TextStyle(
                  color: AppTheme.purple, fontSize: 28,
                  fontWeight: FontWeight.w800, height: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value:           pct,
              minHeight:       9,
              backgroundColor: AppTheme.purple.withValues(alpha: 0.10),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppTheme.purple),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.t('noorani_qaida'),
                style: AppStrings.uiStyle(
                    fontSize: 12, color: AppTheme.textMuted),
              ),
              Text(
                total > 0
                    ? '${(pct * 100).toInt()}% ${AppStrings.t('percent_done')}'
                    : AppStrings.t('start_now'),
                style: AppTheme.accentSmall,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // حالیہ مکمل اسباق سیکشن
  // ──────────────────────────────────────────────────────────
  Widget _recentSection(List<String> completedIds) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.t('recent_lessons'),
          style: AppStrings.uiStyle(
              fontSize: 18, fontWeight: FontWeight.w700,
              color: AppTheme.textDark),
        ),
        const SizedBox(height: 12),

        if (completedIds.isEmpty)
          _noCompletedCard()
        else
          ...completedIds.reversed.take(3).map(_recentLessonTile),
      ],
    );
  }

  Widget _noCompletedCard() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.defaultPadding),
      decoration: BoxDecoration(
        color:        AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: const [
          BoxShadow(color: Color(0x0A000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color:        AppTheme.purple.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(Icons.menu_book_rounded,
                color: AppTheme.textMuted, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              AppStrings.t('no_lessons_yet'),
              style: AppStrings.uiStyle(
                  fontSize: 13, color: AppTheme.textMuted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _recentLessonTile(String lessonId) {
    final String code   = ProgressService.instance.getLessonCode(lessonId);
    final String title  = ProgressService.instance.getLessonTitle(lessonId);
    final int    rating = ProgressService.instance.getLessonRating(lessonId);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(AppTheme.defaultPadding),
      decoration: BoxDecoration(
        color:        AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: const [
          BoxShadow(color: Color(0x0A000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color:        AppTheme.success.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Center(
              child: Icon(Icons.check_rounded, color: AppTheme.success, size: 22),
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(code,  style: AppTheme.label),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: AppTheme.body.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // 0–3 ستارے
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) => Padding(
              padding: const EdgeInsets.only(left: 2),
              child: Icon(
                i < rating
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                color: i < rating
                    ? const Color(0xFFF59E0B)
                    : AppTheme.locked,
                size: 18,
              ),
            )),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // انعامات و بیجز سیکشن
  // ──────────────────────────────────────────────────────────
  Widget _badgesSection(List<_BadgeData> badges) {
    final int earnedCount = badges.where((b) => b.earned).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                AppStrings.t('badges_section'),
                style: AppStrings.uiStyle(
                    fontSize: 18, fontWeight: FontWeight.w700,
                    color: AppTheme.textDark),
              ),
            ),
            Text(
              '$earnedCount / ${badges.length}',
              style: AppTheme.accentMedium,
            ),
          ],
        ),
        const SizedBox(height: 12),

        GridView.builder(
          shrinkWrap: true,
          physics:    const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount:   2,
            mainAxisSpacing:  10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.55,
          ),
          itemCount:   badges.length,
          itemBuilder: (_, i) => _badgeTile(badges[i]),
        ),
      ],
    );
  }

  Widget _badgeTile(_BadgeData b) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: b.earned
            ? b.color.withValues(alpha: 0.07)
            : AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: b.earned
              ? b.color.withValues(alpha: 0.32)
              : const Color(0xFFE4E4EE),
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x0A000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: b.earned
                  ? b.color.withValues(alpha: 0.14)
                  : AppTheme.locked.withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: b.earned
                  ? Text(b.emoji, style: const TextStyle(fontSize: 19))
                  : Opacity(
                      opacity: 0.35,
                      child: Text(b.emoji,
                          style: const TextStyle(fontSize: 19)),
                    ),
            ),
          ),
          const SizedBox(width: 9),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment:  MainAxisAlignment.center,
              children: [
                Text(
                  b.name,
                  style: AppStrings.uiStyle(
                    fontSize:   12,
                    fontWeight: b.earned ? FontWeight.w700 : FontWeight.w600,
                    color: b.earned ? AppTheme.textDark : AppTheme.textMuted,
                    height: 1.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  b.earned ? b.description : b.condition,
                  style: TextStyle(
                    color: b.earned
                        ? b.color.withValues(alpha: 0.85)
                        : AppTheme.textMuted.withValues(alpha: 0.60),
                    fontSize: 10,
                    height:   1.35,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          if (!b.earned) ...[
            const SizedBox(width: 4),
            const Icon(Icons.lock_outline_rounded,
                color: AppTheme.locked, size: 13),
          ],
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // 7 بیجز کی فہرست — AppStrings سے نام اور تفصیل
  // ──────────────────────────────────────────────────────────
  List<_BadgeData> _buildBadges({
    required int  totalStars,
    required int  completedCount,
    required int  currentStreak,
    required bool takhtiOpened,
  }) {
    return [
      _BadgeData(
        emoji:       '🌱',
        name:        AppStrings.t('badge_first_step'),
        description: AppStrings.t('badge_first_step_desc'),
        condition:   AppStrings.t('badge_first_step_cond'),
        color:       const Color(0xFF34C759),
        earned:      completedCount >= 1,
      ),
      _BadgeData(
        emoji:       '⭐',
        name:        AppStrings.t('badge_star_coll'),
        description: AppStrings.t('badge_star_coll_desc'),
        condition:   AppStrings.t('badge_star_coll_cond'),
        color:       const Color(0xFFF59E0B),
        earned:      totalStars >= 10,
      ),
      _BadgeData(
        emoji:       '🌟',
        name:        AppStrings.t('badge_shining'),
        description: AppStrings.t('badge_shining_desc'),
        condition:   AppStrings.t('badge_shining_cond'),
        color:       const Color(0xFFF59E0B),
        earned:      totalStars >= 25,
      ),
      _BadgeData(
        emoji:       '📖',
        name:        AppStrings.t('badge_takhti'),
        description: AppStrings.t('badge_takhti_desc'),
        condition:   AppStrings.t('badge_takhti_cond'),
        color:       const Color(0xFF0891B2),
        earned:      takhtiOpened,
      ),
      _BadgeData(
        emoji:       '🔥',
        name:        AppStrings.t('badge_streak3'),
        description: AppStrings.t('badge_streak3_desc'),
        condition:   AppStrings.t('badge_streak3_cond'),
        color:       const Color(0xFFE8603C),
        earned:      currentStreak >= 3,
      ),
      _BadgeData(
        emoji:       '🏆',
        name:        AppStrings.t('badge_streak7'),
        description: AppStrings.t('badge_streak7_desc'),
        condition:   AppStrings.t('badge_streak7_cond'),
        color:       const Color(0xFF7C5CD6),
        earned:      currentStreak >= 7,
      ),
      _BadgeData(
        emoji:       '🎓',
        name:        AppStrings.t('badge_student'),
        description: AppStrings.t('badge_student_desc'),
        condition:   AppStrings.t('badge_student_cond'),
        color:       const Color(0xFF4338CA),
        earned:      completedCount >= 5,
      ),
    ];
  }

  // ──────────────────────────────────────────────────────────
  // والدین کو رپورٹ
  // ──────────────────────────────────────────────────────────
  Widget _parentInfoCard() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.defaultPadding),
      decoration: BoxDecoration(
        color:        AppTheme.purple.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: AppTheme.purple.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color:        AppTheme.purple.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.mail_outline_rounded,
                color: AppTheme.purple, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              AppStrings.t('parent_report'),
              style: AppStrings.uiStyle(
                  fontSize: 13, fontWeight: FontWeight.w500,
                  color: AppTheme.textDark, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
