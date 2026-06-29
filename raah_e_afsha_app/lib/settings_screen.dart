// ============================================================
//  Settings Screen — ترتیبات کی اسکرین
//
//  HomeScreen پر گیئر آئیکن سے کھلتی ہے
//
//  فیچرز:
//   • روزانہ یاد دہانی toggle (آن/آف)
//   • وقت منتخب کریں — Flutter کا showTimePicker
//   • ترتیبات SettingsService میں محفوظ
//   • notification آن ہونے پر NotificationService.scheduleDaily
//   • notification آف ہونے پر NotificationService.cancelAll
//   • زبان بدلنے پر LanguageListener کے ذریعے اسکرین تازہ ہوتی ہے
// ============================================================

import 'package:flutter/material.dart';
import 'app_strings.dart';
import 'app_theme.dart';
import 'language_service.dart';
import 'notification_service.dart';
import 'settings_service.dart';
import 'widgets/language_toggle_button.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

// LanguageListener: زبان بدلنے پر خودبخود rebuild
class _SettingsScreenState extends State<SettingsScreen>
    with LanguageListener<SettingsScreen> {

  late bool      _reminderOn;
  late TimeOfDay _reminderTime;
  bool           _isLoading = false; // toggle کے دوران spinner

  @override
  void initState() {
    super.initState();
    // موجودہ محفوظ شدہ ترتیبات پڑھیں
    _reminderOn   = SettingsService.instance.reminderOn;
    _reminderTime = SettingsService.instance.reminderTime;
  }

  // ──────────────────────────────────────────────────────────
  // toggle — آن/آف تبدیلی
  // ──────────────────────────────────────────────────────────
  Future<void> _toggleReminder(bool v) async {
    setState(() => _isLoading = true);

    await SettingsService.instance.setReminderOn(v);

    if (v) {
      // Android 13+ پر permission مانگیں، پھر شیڈول
      await NotificationService.instance.requestPermission();
      await NotificationService.instance.scheduleDaily(_reminderTime);
    } else {
      await NotificationService.instance.cancelAll();
    }

    if (mounted) setState(() { _reminderOn = v; _isLoading = false; });
  }

  // ──────────────────────────────────────────────────────────
  // وقت منتخب کریں
  // ──────────────────────────────────────────────────────────
  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context:     context,
      initialTime: _reminderTime,
      helpText:    'یاد دہانی کا وقت',
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child:         child!,
      ),
    );
    if (picked == null || !mounted) return;

    await SettingsService.instance.setReminderTime(picked);

    // یاد دہانی آن ہو تو نئے وقت پر دوبارہ شیڈول
    if (_reminderOn) {
      await NotificationService.instance.scheduleDaily(picked);
    }

    setState(() => _reminderTime = picked);
  }

  // وقت HH:MM فارمیٹ میں
  String _formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  // ──────────────────────────────────────────────────────────
  // build
  // ──────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: _appBar(),
      body: SafeArea(
        child: Directionality(
          // زبان کے مطابق سمت — AppStrings.dir: RTL (اردو) یا LTR (انگریزی)
          textDirection: AppStrings.dir,
          child: ListView(
            padding: const EdgeInsets.all(AppTheme.defaultPadding),
            children: [

              // سیکشن لیبل
              Text(
                AppStrings.t('reminders'),
                style: AppTheme.subheading.copyWith(fontSize: 15),
              ),
              const SizedBox(height: 12),

              // یاد دہانی کارڈ
              _reminderCard(),

              const SizedBox(height: 32),

              // ایپ کی معلومات
              _infoTile(),
            ],
          ),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // AppBar — زبان بٹن AppBar actions میں
  // ──────────────────────────────────────────────────────────
  PreferredSizeWidget _appBar() {
    return AppBar(
      backgroundColor:  AppTheme.bg,
      elevation:        0,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded,
            color: AppTheme.textDark, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        AppStrings.t('settings'),
        style: AppStrings.uiStyle(
          fontSize:   19,
          fontWeight: FontWeight.w700,
          color:      AppTheme.textDark,
        ),
      ),
      centerTitle: true,
      actions: const [
        // زبان بٹن — ہر اسکرین پر موجود
        Padding(
          padding: EdgeInsets.only(right: 12),
          child:   LanguageToggleButton(),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: const Color(0xFFEEEEF5)),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // یاد دہانی کارڈ — toggle + وقت منتخب
  // ──────────────────────────────────────────────────────────
  Widget _reminderCard() {
    return Container(
      decoration: BoxDecoration(
        color:        AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: const [
          BoxShadow(
            color:      Color(0x0D000000),
            blurRadius: 12,
            offset:     Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          // ── Toggle قطار ──────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.defaultPadding,
                vertical:   16),
            child: Row(
              children: [

                // آئیکن چکر
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    color: AppTheme.purple.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.notifications_rounded,
                    color: AppTheme.purple,
                    size:  22,
                  ),
                ),
                const SizedBox(width: 14),

                // عنوان + وضاحت
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.t('daily_reminder'),
                        style: AppStrings.uiStyle(
                          fontSize:   15,
                          fontWeight: FontWeight.w600,
                          color:      AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppStrings.t('reminder_desc'),
                        style: AppStrings.uiStyle(
                          fontSize: 12,
                          color:    AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),

                // toggle یا spinner
                _isLoading
                    ? const SizedBox(
                        width: 24, height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: AppTheme.purple,
                        ),
                      )
                    : Switch(
                        value:            _reminderOn,
                        onChanged:        _toggleReminder,
                        activeThumbColor: AppTheme.purple,
                        activeTrackColor:
                            AppTheme.purple.withValues(alpha: 0.45),
                      ),
              ],
            ),
          ),

          // ── وقت منتخب کریں — صرف آن ہونے پر ───────────
          if (_reminderOn) ...[
            const Divider(
              height: 1, indent: 16, endIndent: 16,
              color: Color(0xFFEEEEF5),
            ),
            InkWell(
              onTap:        _pickTime,
              borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(AppTheme.cardRadius)),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.defaultPadding,
                    vertical:   16),
                child: Row(
                  children: [

                    // گھڑی آئیکن
                    Container(
                      width: 42, height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B)
                            .withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.access_time_rounded,
                        color: Color(0xFFF59E0B),
                        size:  22,
                      ),
                    ),
                    const SizedBox(width: 14),

                    // لیبل + موجودہ وقت
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.t('select_time'),
                            style: AppStrings.uiStyle(
                              fontSize:   15,
                              fontWeight: FontWeight.w600,
                              color:      AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatTime(_reminderTime),
                            style: const TextStyle(
                              color:      AppTheme.purple,
                              fontSize:   14,
                              fontWeight: FontWeight.w700,
                              height:     1.2,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // شیورون
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppTheme.textMuted,
                      size:  22,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // ایپ کی معلومات ٹائل
  // ──────────────────────────────────────────────────────────
  Widget _infoTile() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.defaultPadding),
      decoration: BoxDecoration(
        color:        AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: const [
          BoxShadow(
            color:      Color(0x0D000000),
            blurRadius: 12,
            offset:     Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: AppTheme.success.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.auto_stories_rounded,
              color: AppTheme.success,
              size:  22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.t('app_name'),
                  style: AppStrings.uiStyle(
                    fontSize:   15,
                    fontWeight: FontWeight.w600,
                    color:      AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppStrings.t('version'),
                  style: AppStrings.uiStyle(
                    fontSize: 12,
                    color:    AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
