// ============================================================
//  SettingsService — ترتیبات محفوظ کرنے کا نظام
//
//  SharedPreferences پر مبنی سنگلٹن (ProgressService کی طرح)
//
//  محفوظ شدہ چابیاں:
//   settings_reminder_on    → bool     یاد دہانی آن/آف
//   settings_reminder_hour  → int      یاد دہانی کا گھنٹہ (0–23)
//   settings_reminder_min   → int      یاد دہانی کے منٹ (0–59)
// ============================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  // سنگلٹن — پوری ایپ میں ایک ہی مثال
  static final SettingsService instance = SettingsService._();
  SettingsService._();

  SharedPreferences? _prefs;

  // ── ابتداء — main() میں ایک بار await کریں ─────────────────
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ── چابیاں ──────────────────────────────────────────────────
  static const _kReminderOn   = 'settings_reminder_on';
  static const _kReminderHour = 'settings_reminder_hour';
  static const _kReminderMin  = 'settings_reminder_min';

  // ── پڑھنا ───────────────────────────────────────────────────

  bool get reminderOn =>
      _prefs?.getBool(_kReminderOn) ?? false;

  int get reminderHour =>
      _prefs?.getInt(_kReminderHour) ?? 20; // پہلے سے شام 8 بجے

  int get reminderMin =>
      _prefs?.getInt(_kReminderMin) ?? 0;

  TimeOfDay get reminderTime =>
      TimeOfDay(hour: reminderHour, minute: reminderMin);

  // ── لکھنا ───────────────────────────────────────────────────

  Future<void> setReminderOn(bool v) async =>
      _prefs?.setBool(_kReminderOn, v);

  Future<void> setReminderTime(TimeOfDay t) async {
    await _prefs?.setInt(_kReminderHour, t.hour);
    await _prefs?.setInt(_kReminderMin,  t.minute);
  }
}
