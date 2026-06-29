// ============================================================
//  راہِ افشاں — ایپ کا داخلی دروازہ
//  SharedPreferences جانچ کر روٹنگ طے کرتا ہے:
//    نام محفوظ ہو  →  HomeScreen
//    نام نہ ہو     →  OnboardingScreen (پہلی بار)
// ============================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme.dart';
import 'home_screen.dart';
import 'language_service.dart';
import 'notification_service.dart';
import 'onboarding_screen.dart';
import 'progress_service.dart';
import 'settings_service.dart';

// SharedPreferences چابیاں — onboarding_screen.dart کے ساتھ مماثل
const _kName        = 'child_name';
const _kAvatarIndex = 'avatar_index';

// ── ایپ شروع ─────────────────────────────────────────────────
// WidgetsFlutterBinding.ensureInitialized() ضروری ہے کیونکہ
// main() میں SharedPreferences await کیا جا رہا ہے
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // پیش رفت سروس شروع — SharedPreferences کیش میں لوڈ
  await ProgressService.instance.init();

  // ترتیبات سروس — reminder on/off + وقت
  await SettingsService.instance.init();

  // زبان سروس — اردو / انگریزی ترجیح لوڈ
  await LanguageService.instance.init();

  // اطلاع سروس — timezone + plugin ابتداء
  await NotificationService.instance.init();

  // اگر یاد دہانی آن ہے تو ایپ کھلنے پر دوبارہ شیڈول (reboot recovery)
  if (SettingsService.instance.reminderOn) {
    await NotificationService.instance
        .scheduleDaily(SettingsService.instance.reminderTime);
  }

  final prefs       = await SharedPreferences.getInstance();
  final childName   = prefs.getString(_kName);
  final avatarIndex = prefs.getInt(_kAvatarIndex) ?? 0;

  runApp(RaahEAfshaApp(
    savedName:        childName,
    savedAvatarIndex: avatarIndex,
  ));
}

// ─────────────────────────────────────────────────────────────
// MaterialApp — واحد تھیم، آن بورڈنگ / گھر روٹنگ
// ─────────────────────────────────────────────────────────────
class RaahEAfshaApp extends StatelessWidget {
  final String? savedName;        // null = پہلی بار
  final int     savedAvatarIndex;

  const RaahEAfshaApp({
    super.key,
    required this.savedName,
    required this.savedAvatarIndex,
  });

  @override
  Widget build(BuildContext context) {
    // نام خالی یا نہ ہو تو آن بورڈنگ، ورنہ سیدھا گھر
    final Widget startScreen =
        (savedName == null || savedName!.isEmpty)
            ? const OnboardingScreen()
            : HomeScreen(
                childName:   savedName!,
                avatarIndex: savedAvatarIndex,
              );

    return MaterialApp(
      title:                    'راہِ افشاں',
      debugShowCheckedModeBanner: false,
      theme:                    AppTheme.themeData, // پوری ایپ کا واحد تھیم
      home:                     startScreen,
    );
  }
}
