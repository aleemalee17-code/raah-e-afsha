// ============================================================
//  Avatar Data — اوتار کا مشترکہ ڈیٹا
//  home_screen, onboarding_screen, اور profile_screen
//  تینوں یہاں سے AvatarOption اور kAvatarOptions درآمد کرتی ہیں
//  (circular import سے بچنے کے لیے الگ فائل)
// ============================================================

import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────
// ایک اوتار آپشن: رنگ + آئیکن
// ─────────────────────────────────────────────────────────────
class AvatarOption {
  final Color    color;
  final IconData icon;
  const AvatarOption({required this.color, required this.icon});
}

/// تمام اوتار — آن بورڈنگ پکر، گھر اسکرین، اور پروفائل سب یہی استعمال کریں
const kAvatarOptions = <AvatarOption>[
  AvatarOption(color: Color(0xFF7C5CD6), icon: Icons.brightness_2_rounded),  // چاند
  AvatarOption(color: Color(0xFF0EA5E9), icon: Icons.auto_stories_rounded),  // کتاب
  AvatarOption(color: Color(0xFF34C759), icon: Icons.spa_rounded),           // پھول
  AvatarOption(color: Color(0xFFF59E0B), icon: Icons.wb_sunny_rounded),      // سورج
  AvatarOption(color: Color(0xFFE8603C), icon: Icons.favorite_rounded),      // دل
  AvatarOption(color: Color(0xFF6366F1), icon: Icons.star_rounded),          // ستارہ
];
