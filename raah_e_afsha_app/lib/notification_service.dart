// ============================================================
//  NotificationService — روزانہ یاد دہانی
//
//  flutter_local_notifications پر مبنی سنگلٹن
//
//  init()        → timezone + plugin ابتداء
//  scheduleDaily → مقررہ وقت پر روزانہ اطلاع شیڈول
//  cancelAll     → تمام اطلاعات منسوخ
//
//  Android scheduling:
//   inexactAllowWhileIdle استعمال ہوتا ہے —
//   SCHEDULE_EXACT_ALARM کی اجازت کی ضرورت نہیں،
//   وقت کے ≈15 منٹ کے اندر ملتی ہے
// ============================================================

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  // سنگلٹن — پوری ایپ میں ایک ہی مثال
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();

  // ── اطلاع چینل (Android 8+) ────────────────────────────────
  static const _kChannelId    = 'raah_e_afsha_daily';
  static const _kChannelName  = 'روزانہ یاد دہانی';
  static const _kNotifId      = 0;           // واحد یاد دہانی ID
  static const _kTitle        = 'راہِ افشاں'; // اطلاع کا عنوان

  // ── گھومتے ہوئے اردو پیغامات ───────────────────────────────
  static const _kMessages = <String>[
    'آئیے! آج کا سبق پڑھیں 📖',
    'اپنا سلسلہ برقرار رکھیں 🔥',
    'آج بھی کچھ نیا سیکھتے ہیں!',
    'آپ کے ستارے آپ کا انتظار کر رہے ہیں ⭐',
    'تھوڑی دیر میں بہت کچھ سیکھ سکتے ہیں 🌟',
  ];

  // ── ابتداء — main() میں await کریں ─────────────────────────
  Future<void> init() async {
    // تمام دنیا کی timezone ڈیٹا لوڈ کریں
    tz_data.initializeTimeZones();

    // آلے کی مقامی timezone سیٹ کریں
    // DateTime.now().timeZoneName — Android پر اکثر IANA نام دیتا ہے (مثلاً "Asia/Karachi")
    // اگر وہ ناکام ہو تو UTC پر واپس آئیں
    try {
      tz.setLocalLocation(tz.getLocation(DateTime.now().timeZoneName));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    // Android plugin ابتداء — launcher آئیکن بطور notification icon
    const androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(initSettings);
  }

  // ── Android 13+ (API 33+) پر notification permission مانگیں ──
  Future<void> requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // ── روزانہ اطلاع شیڈول کریں ────────────────────────────────
  //
  // منطق:
  //  • پہلے سب منسوخ کریں تاکہ دوہری اطلاع نہ آئے
  //  • آج کا وقت گزر گیا ہو تو کل کے لیے شیڈول ہوگا
  //  • matchDateTimeComponents: time → ہر روز اسی وقت پر دہرائے گا
  Future<void> scheduleDaily(TimeOfDay time) async {
    await _plugin.cancelAll(); // پرانا شیڈول صاف

    // پیغام گھومتا ہے — ہر reschedule پر نیا
    final body =
        _kMessages[Random().nextInt(_kMessages.length)];

    final androidDetails = AndroidNotificationDetails(
      _kChannelId,
      _kChannelName,
      channelDescription: 'راہِ افشاں روزانہ سیکھنے کی یاد دہانی',
      importance: Importance.high,
      priority:   Priority.high,
      icon:       '@mipmap/ic_launcher',
    );

    await _plugin.zonedSchedule(
      _kNotifId,
      _kTitle,
      body,
      _nextInstance(time),
      NotificationDetails(android: androidDetails),
      // inexact — SCHEDULE_EXACT_ALARM کی اجازت کے بغیر کام کرتا ہے
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      // ہر روز اسی گھنٹے:منٹ پر
      matchDateTimeComponents: DateTimeComponents.time,
      // iOS/macOS کے لیے ضروری پیرامیٹر (Android پر نظر انداز ہوتا ہے)
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // ── تمام اطلاعات منسوخ کریں ────────────────────────────────
  Future<void> cancelAll() => _plugin.cancelAll();

  // ── اگلی مناسب تاریخ/وقت — آج یا کل ─────────────────────
  tz.TZDateTime _nextInstance(TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year, now.month, now.day,
      time.hour, time.minute,
    );
    // آج کا وقت گزر گیا ہو تو کل شیڈول
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
