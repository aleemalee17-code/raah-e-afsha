// ============================================================
//  Profile Screen — میرا پروفائل اور ترتیبات
//  HomeScreen کے IndexedStack میں ٹیب 2 کے طور پر چلتی ہے
//  Scaffold نہیں — parent Scaffold استعمال کرتی ہے
// ============================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme.dart';
import 'avatar_data.dart'; // AvatarOption, kAvatarOptions

// SharedPreferences چابیاں — main.dart اور onboarding_screen.dart کے ساتھ مماثل
const _kName        = 'child_name';
const _kAvatarIndex = 'avatar_index';

// ─────────────────────────────────────────────────────────────
// پروفائل اسکرین
// StatefulWidget کیونکہ آواز ٹوگل کی مقامی حالت ہے
// ─────────────────────────────────────────────────────────────
class ProfileScreen extends StatefulWidget {
  final String childName;    // HomeScreen سے آتا ہے
  final int    avatarIndex;  // HomeScreen سے آتا ہے

  // نام یا اوتار بدلنے پر HomeScreen کو آگاہ کریں
  final ValueChanged<String> onNameChanged;
  final ValueChanged<int>    onAvatarChanged;

  const ProfileScreen({
    super.key,
    required this.childName,
    required this.avatarIndex,
    required this.onNameChanged,
    required this.onAvatarChanged,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // آواز کی حالت — ابھی صرف UI (Phase 5 میں کام کرے گا)
  bool _soundEnabled = true;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.defaultPadding, 22,
          AppTheme.defaultPadding, 30,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            // ── 1. صفحے کا عنوان ─────────────────────────────
            _pageTitle(),
            const SizedBox(height: 20),

            // ── 2. ہیڈر کارڈ: بڑا اوتار + نام + لقب ──────────
            _headerCard(),
            const SizedBox(height: 24),

            // ── 3. ترتیبات ────────────────────────────────────
            _sectionLabel('ترتیبات'),
            const SizedBox(height: 10),
            _settingsCard(context),
            const SizedBox(height: 24),

            // ── 4. ایپ کے بارے میں ────────────────────────────
            _sectionLabel('ایپ کے بارے میں'),
            const SizedBox(height: 10),
            _aboutCard(),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // صفحے کا عنوان
  // ──────────────────────────────────────────────────────────
  Widget _pageTitle() {
    return const Text('میرا پروفائل', style: AppTheme.heading);
  }

  Widget _sectionLabel(String text) {
    return Text(text, style: AppTheme.subheading);
  }

  // ──────────────────────────────────────────────────────────
  // ہیڈر کارڈ: اوتار (بڑا) + نام + لقب + ستارے بیج
  // ──────────────────────────────────────────────────────────
  Widget _headerCard() {
    final AvatarOption av =
        kAvatarOptions[widget.avatarIndex.clamp(0, kAvatarOptions.length - 1)];

    return Container(
      padding: const EdgeInsets.all(AppTheme.defaultPadding + 2),
      decoration: AppTheme.cardDecoration(),
      child: Row(
        children: [
          // بڑا اوتار دائرہ
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(
              color:  av.color.withValues(alpha: 0.14),
              shape:  BoxShape.circle,
              border: Border.all(
                color: av.color.withValues(alpha: 0.35),
                width: 2,
              ),
            ),
            child: Icon(av.icon, color: av.color, size: 34),
          ),
          const SizedBox(width: 16),

          // نام + لقب + ستارے
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // بچے کا نام
                Text(
                  widget.childName,
                  style: AppTheme.subheading,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),

                // لقب
                const Text(
                  'نورانی قاعدہ کا طالب علم',
                  style: AppTheme.label,
                ),
                const SizedBox(height: 8),

                // ستارے بیج
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color:  AppTheme.purple.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: AppTheme.purple.withValues(alpha: 0.20)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded,
                          color: AppTheme.purple, size: 11),
                      SizedBox(width: 4),
                      Text('248 ستارے', style: AppTheme.accentSmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // ترتیبات کارڈ — چار قطاریں، ایک سفید کارڈ میں
  // ──────────────────────────────────────────────────────────
  Widget _settingsCard(BuildContext context) {
    return Container(
      decoration: AppTheme.cardDecoration(),
      child: Column(
        children: [
          // ─── نام تبدیل کریں ──────────────────────────────
          _settingsRow(
            icon:      Icons.edit_rounded,
            iconColor: AppTheme.purple,
            label:     'نام تبدیل کریں',
            onTap:     () => _showEditNameDialog(context),
          ),
          _rowDivider(),

          // ─── اوتار تبدیل کریں ────────────────────────────
          _settingsRow(
            icon:      Icons.face_rounded,
            iconColor: const Color(0xFF0EA5E9),
            label:     'اوتار تبدیل کریں',
            onTap:     () => _showAvatarPicker(context),
          ),
          _rowDivider(),

          // ─── آواز ٹوگل ────────────────────────────────────
          // پوری قطار ٹیپ کرنے سے بھی ٹوگل ہو
          _settingsRow(
            icon:      Icons.volume_up_rounded,
            iconColor: AppTheme.success,
            label:     'آواز',
            onTap:     () => setState(() => _soundEnabled = !_soundEnabled),
            trailing:  Switch(
              value:       _soundEnabled,
              onChanged:   (v) => setState(() => _soundEnabled = v),
              activeThumbColor: AppTheme.purple,
            ),
          ),
          _rowDivider(),

          // ─── والدین کا حصہ ───────────────────────────────
          _settingsRow(
            icon:      Icons.family_restroom_rounded,
            iconColor: const Color(0xFFE8603C),
            label:     'والدین کا حصہ',
            onTap:     () => _showComingSoon(context),
          ),
        ],
      ),
    );
  }

  // ── ایک ترتیبات قطار ──────────────────────────────────────
  Widget _settingsRow({
    required IconData icon,
    required Color    iconColor,
    required String   label,
    VoidCallback? onTap,
    Widget?       trailing,
  }) {
    return GestureDetector(
      onTap:    onTap,
      behavior: HitTestBehavior.opaque, // کارڈ کے خالی حصے بھی ٹیپ پکڑیں
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            // گول مربع آئیکن
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color:        iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),

            // لیبل
            Expanded(child: Text(label, style: AppTheme.body)),

            // دائیں جانب: کسٹم ویجیٹ یا ڈیفالٹ تیر
            trailing ??
                const Icon(Icons.chevron_right_rounded,
                    color: AppTheme.textMuted, size: 20),
          ],
        ),
      ),
    );
  }

  // قطاروں کے درمیان پتلی لکیر — آئیکن کے بعد سے شروع
  Widget _rowDivider() {
    return const Padding(
      padding: EdgeInsets.only(left: 66),
      child: Divider(height: 1, color: Color(0xFFF0EFF5)),
    );
  }

  // ──────────────────────────────────────────────────────────
  // ایپ کے بارے میں کارڈ
  // ──────────────────────────────────────────────────────────
  Widget _aboutCard() {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical:   AppTheme.defaultPadding + 4,
        horizontal: AppTheme.defaultPadding,
      ),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        children: [
          // بنفشی گریڈیئنٹ آئیکن
          Container(
            width: 58, height: 58,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.purple, AppTheme.purpleLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color:      AppTheme.purple.withValues(alpha: 0.28),
                  blurRadius: 14,
                  offset:     const Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(Icons.brightness_2_rounded,
                color: Colors.white, size: 28),
          ),
          const SizedBox(height: 14),

          // ایپ کا نام
          const Text(
            'راہِ افشا',
            textAlign: TextAlign.center,
            style: TextStyle(
              color:      AppTheme.textDark,
              fontSize:   22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),

          // مختصر وضاحت
          const Text(
            'بچوں کے لیے نورانی تعلیم',
            textAlign: TextAlign.center,
            style:     AppTheme.label,
          ),
          const SizedBox(height: 14),

          // ورژن بیج
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color:        AppTheme.bg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('ورژن 1.0.0', style: AppTheme.label),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // ڈائیلاگ: نام تبدیل کریں
  // ──────────────────────────────────────────────────────────
  void _showEditNameDialog(BuildContext context) {
    final ctrl = TextEditingController(text: widget.childName);

    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor:  AppTheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        ),
        titlePadding:   const EdgeInsets.fromLTRB(20, 20, 20, 4),
        contentPadding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
        title: const Text(
          'نام تبدیل کریں',
          textAlign: TextAlign.right,
          style:     AppTheme.subheading,
        ),
        content: TextField(
          controller:         ctrl,
          style:              AppTheme.body,
          textDirection:      TextDirection.rtl,
          textCapitalization: TextCapitalization.words,
          autofocus:          true,
          decoration: InputDecoration(
            hintText:  'نیا نام لکھیں',
            hintStyle: AppTheme.label,
            filled:    true,
            fillColor: AppTheme.bg,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.locked),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppTheme.purple, width: 1.5),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.locked),
            ),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 12),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text(
              'منسوخ',
              style: TextStyle(color: AppTheme.textMuted),
            ),
          ),
          TextButton(
            onPressed: () async {
              final newName = ctrl.text.trim();
              if (newName.isEmpty) return;

              // SharedPreferences میں محفوظ کریں
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString(_kName, newName);

              // HomeScreen کو آگاہ کریں — وہاں setState سے UI اپ ڈیٹ ہو گا
              widget.onNameChanged(newName);

              if (dialogCtx.mounted) Navigator.pop(dialogCtx);
            },
            child: const Text(
              'محفوظ کریں',
              style: TextStyle(
                color:      AppTheme.purple,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // باٹم شیٹ: اوتار تبدیل کریں
  // ──────────────────────────────────────────────────────────
  void _showAvatarPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context:         context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.defaultPadding, 16,
          AppTheme.defaultPadding, 32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ہینڈل بار
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color:        AppTheme.locked,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 18),
            const Text('اوتار چنیں', style: AppTheme.subheading),
            const SizedBox(height: 20),

            // 6 اوتار دائرے — منتخب پر بنفشی انگوٹھی
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(kAvatarOptions.length, (i) {
                final bool         selected = i == widget.avatarIndex;
                final AvatarOption opt      = kAvatarOptions[i];

                return GestureDetector(
                  onTap: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setInt(_kAvatarIndex, i);

                    // HomeScreen کو آگاہ کریں — وہاں UI اپ ڈیٹ ہو گا
                    widget.onAvatarChanged(i);

                    if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 54, height: 54,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: opt.color.withValues(alpha: 0.14),
                      border: Border.all(
                        color: selected
                            ? AppTheme.purple
                            : Colors.transparent,
                        width: 2.5,
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: AppTheme.purple.withValues(alpha: 0.22),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : null,
                    ),
                    child: Icon(opt.icon, color: opt.color, size: 26),
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // "جلد آ رہا ہے" — والدین کے حصے کا placeholder
  // ──────────────────────────────────────────────────────────
  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('یہ فیچر جلد آ رہا ہے'),
        backgroundColor: AppTheme.purple,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
