// سبق کا حالت بیج — مکمل / جاری / بند
import 'package:flutter/material.dart';
import '../app_theme.dart';

/// سبق کی تین حالتیں
enum BadgeStatus { completed, current, locked }

class LessonBadge extends StatelessWidget {
  final int number;
  final BadgeStatus status;

  /// بیج کا سائز — default 52
  final double size;

  const LessonBadge({
    super.key,
    required this.number,
    required this.status,
    this.size = 52,
  });

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case BadgeStatus.completed:
        return _completedBadge();
      case BadgeStatus.current:
        return _currentBadge();
      case BadgeStatus.locked:
        return _lockedBadge();
    }
  }

  // ── مکمل: سبز چیک ─────────────────────────────────────────
  Widget _completedBadge() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppTheme.success.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTheme.cardRadius - 4),
        border: Border.all(
          color: AppTheme.success.withValues(alpha: 0.40),
        ),
      ),
      child: const Icon(
        Icons.check_rounded,
        color: AppTheme.success,
        size: 24,
      ),
    );
  }

  // ── جاری: بنفشی پس منظر + نمبر + LESSON ──────────────────
  Widget _currentBadge() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppTheme.purple,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius - 4),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            number.toString().padLeft(2, '0'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          const Text(
            'LESSON',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 7,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  // ── بند: سرمئی پس منظر + نمبر + LESSON ──────────────────
  Widget _lockedBadge() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppTheme.locked,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius - 4),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            number.toString().padLeft(2, '0'),
            style: const TextStyle(
              color: AppTheme.textDark,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          const Text('LESSON', style: AppTheme.labelTiny),
        ],
      ),
    );
  }
}
