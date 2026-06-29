// ============================================================
//  LanguageService — زبان کا نظام
//
//  SharedPreferences میں 'ur' یا 'en' محفوظ کرتا ہے
//  ValueNotifier<String> — تمام مشترک اسکرینیں خودبخود تازہ ہوتی ہیں
//
//  استعمال:
//   • LanguageService.instance.language       → 'ur' یا 'en'
//   • LanguageService.instance.isUrdu         → bool
//   • LanguageService.instance.toggleLanguage() → زبان بدلیں
//   • with LanguageListener mixin              → State خودبخود rebuild
// ============================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageService {
  // سنگلٹن — پوری ایپ میں ایک ہی نمونہ
  static final LanguageService instance = LanguageService._();
  LanguageService._();

  SharedPreferences? _prefs;
  static const _kKey = 'app_language';

  // ValueNotifier: جب بدلے گا تو تمام listeners notify ہوں گے
  final ValueNotifier<String> languageNotifier =
      ValueNotifier<String>('ur');

  // ── آسان رسائی ──────────────────────────────────────────────
  String get language => languageNotifier.value;
  bool   get isUrdu   => language == 'ur';
  bool   get isEn     => language == 'en';

  // ── ابتداء — main() میں ایک بار await کریں ─────────────────
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final saved = _prefs?.getString(_kKey) ?? 'ur';
    languageNotifier.value = saved;
  }

  // ── زبان مقرر کریں ─────────────────────────────────────────
  Future<void> setLanguage(String lang) async {
    if (lang != 'ur' && lang != 'en') return;
    await _prefs?.setString(_kKey, lang);
    languageNotifier.value = lang; // ValueNotifier listeners کو notify
  }

  // ── اردو ↔ انگریزی ─────────────────────────────────────────
  Future<void> toggleLanguage() async {
    await setLanguage(isUrdu ? 'en' : 'ur');
  }
}

// ─────────────────────────────────────────────────────────────
// LanguageListener — StatefulWidget State کے لیے mixin
//
//  کسی بھی State میں شامل کریں:
//    class _MyState extends State<My> with LanguageListener<My> { … }
//
//  یہ mixin initState میں listener لگاتا ہے اور dispose میں ہٹاتا ہے
//  زبان بدلنے پر setState() خودبخود کہا جاتا ہے — اسکرین تازہ ہوتی ہے
// ─────────────────────────────────────────────────────────────
mixin LanguageListener<T extends StatefulWidget> on State<T> {
  void _onLangChange() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    LanguageService.instance.languageNotifier
        .addListener(_onLangChange);
  }

  @override
  void dispose() {
    LanguageService.instance.languageNotifier
        .removeListener(_onLangChange);
    super.dispose();
  }
}
