// ============================================================
//  LanguageToggleButton — زبان تبدیل کرنے کا بٹن
//
//  ValueListenableBuilder استعمال کرتا ہے — والدین کو rebuild
//  کرنے کی ضرورت نہیں۔ ہر اسکرین کے AppBar یا top row میں رکھیں۔
//
//  اردو موڈ میں: "EN" دکھاتا ہے (دبائیں تو انگریزی)
//  انگریزی موڈ میں: "اردو" دکھاتا ہے (دبائیں تو اردو)
// ============================================================

import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../language_service.dart';

class LanguageToggleButton extends StatelessWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: LanguageService.instance.languageNotifier,
      builder: (context, lang, _) {
        final bool isUrdu = lang == 'ur';
        return GestureDetector(
          onTap: () => LanguageService.instance.toggleLanguage(),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color:        AppTheme.purple.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppTheme.purple.withValues(alpha: 0.28),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.language_rounded,
                  color: AppTheme.purple,
                  size:  14,
                ),
                const SizedBox(width: 4),
                Text(
                  // اردو میں ہیں → "EN" دکھائیں؛ انگریزی میں ہیں → "اردو"
                  isUrdu ? 'EN' : 'اردو',
                  style: const TextStyle(
                    color:      AppTheme.purple,
                    fontSize:   12,
                    fontWeight: FontWeight.w700,
                    height:     1.0,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
