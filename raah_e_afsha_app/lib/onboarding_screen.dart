// ============================================================
//  Onboarding Screen — آن بورڈنگ اسکرین
//  پہلی بار کھلنے پر نام اور اوتار لیتا ہے
//  shared_preferences میں محفوظ کرتا ہے، پھر HomeScreen پر جاتا ہے
// ============================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme.dart';
import 'avatar_data.dart'; // AvatarOption, kAvatarOptions
import 'home_screen.dart'; // HomeScreen

// SharedPreferences کی چابیاں
const _kName        = 'child_name';
const _kAvatarIndex = 'avatar_index';

// ─────────────────────────────────────────────────────────────
// آن بورڈنگ اسکرین
// ─────────────────────────────────────────────────────────────
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _nameController = TextEditingController();
  int  _selectedAvatar  = 0;    // پہلا اوتار ڈیفالٹ
  bool _saving          = false; // محفوظ کرتے وقت بٹن لوڈنگ

  @override
  void dispose() {
    _nameController.dispose(); // میموری صاف کریں
    super.dispose();
  }

  // ── نام اور اوتار محفوظ کریں، پھر HomeScreen پر جائیں ───
  Future<void> _handleStart() async {
    final name = _nameController.text.trim();

    // خالی نام نہیں چلے گا
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('براہ کرم بچے کا نام لکھیں'),
          backgroundColor: AppTheme.purple,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    setState(() => _saving = true);

    // SharedPreferences میں محفوظ کریں
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kName,        name);
    await prefs.setInt   (_kAvatarIndex, _selectedAvatar);

    if (!mounted) return;

    // آن بورڈنگ ہٹائیں، HomeScreen لگائیں
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomeScreen(
          childName:   name,
          avatarIndex: _selectedAvatar,
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // بناوٹ
  // ──────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg, // روشن پس منظر
      resizeToAvoidBottomInset: true, // کی بورڈ کے لیے جگہ
      body: SafeArea(
        child: Column(
          children: [
            // اوپر کا مواد — کی بورڈ آنے پر اسکرول ہو
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.defaultPadding, 36,
                  AppTheme.defaultPadding, AppTheme.defaultPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _appIcon(),
                    const SizedBox(height: 22),
                    _titleSection(),
                    const SizedBox(height: 32),
                    _nameInputCard(),
                    const SizedBox(height: 16),
                    _avatarPickerCard(),
                  ],
                ),
              ),
            ),

            // "شروع کریں" بٹن — ہمیشہ نیچے مقرر
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.defaultPadding, 8,
                AppTheme.defaultPadding, AppTheme.defaultPadding,
              ),
              child: _startButton(),
            ),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // بنفشی گریڈیئنٹ آئیکن — چاند
  // ──────────────────────────────────────────────────────────
  Widget _appIcon() {
    return Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.purple, AppTheme.purpleLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppTheme.purple.withValues(alpha: 0.35),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Icon(
        Icons.brightness_2_rounded, // چاند — اسلامی لرننگ ایپ
        color: Colors.white,
        size: 42,
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // ایپ کا نام اور خیرمقدم کی سطر
  // ──────────────────────────────────────────────────────────
  Widget _titleSection() {
    return Column(
      children: const [
        Text(
          'راہِ افشا',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.textDark, // 0xFF1F2230
            fontSize: 34,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'آؤ، نورانی قاعدہ سیکھیں',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.textMuted, // 0xFF8A8A9A
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  // ──────────────────────────────────────────────────────────
  // نام درج کرنے کا کارڈ
  // ──────────────────────────────────────────────────────────
  Widget _nameInputCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.defaultPadding),
      decoration: AppTheme.cardDecoration(), // سفید + ہلکا سایہ
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // لیبل
          const Text('بچے کا نام', style: AppTheme.label),
          const SizedBox(height: 8),

          // ٹیکسٹ فیلڈ — بنفشی فوکس بارڈر
          TextField(
            controller:    _nameController,
            style:         AppTheme.body,
            textDirection: TextDirection.rtl,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText:  'نام یہاں لکھیں',
              hintStyle: AppTheme.label,
              filled:    true,
              fillColor: AppTheme.bg,
              prefixIcon: const Icon(
                Icons.person_outline_rounded,
                color: AppTheme.textMuted,
              ),
              // عام حالت
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.locked),
              ),
              // فوکس حالت — بنفشی کنارہ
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
                  horizontal: 14, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // اوتار پکر کارڈ
  // ──────────────────────────────────────────────────────────
  Widget _avatarPickerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.defaultPadding),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('اپنا اوتار چنیں', style: AppTheme.label),
          const SizedBox(height: 14),

          // 6 اوتار دائروں کی قطار
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(kAvatarOptions.length, (i) {
              final bool         selected = i == _selectedAvatar;
              final AvatarOption option   = kAvatarOptions[i];

              return GestureDetector(
                onTap: () => setState(() => _selectedAvatar = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: option.color.withValues(alpha: 0.12),
                    // منتخب: بنفشی انگوٹھی — غیر منتخب: شفاف
                    border: Border.all(
                      color: selected
                          ? AppTheme.purple  // بنفشی رنگ
                          : Colors.transparent,
                      width: 2.5,
                    ),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: AppTheme.purple.withValues(alpha: 0.22),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(option.icon, color: option.color, size: 24),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // "شروع کریں" بٹن — لوڈنگ اسٹیٹ کے ساتھ
  // ──────────────────────────────────────────────────────────
  Widget _startButton() {
    return GestureDetector(
      onTap: _saving ? null : _handleStart,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: _saving
              ? AppTheme.purple.withValues(alpha: 0.65)
              : AppTheme.purple,
          borderRadius: BorderRadius.circular(99),
          boxShadow: [
            BoxShadow(
              color: AppTheme.purple.withValues(alpha: 0.30),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: _saving
            // محفوظ ہو رہا ہے — چھوٹا سرکل اسپنر
            ? const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                ),
              )
            // عام حالت
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'شروع کریں',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward_rounded,
                      color: Colors.white, size: 20),
                ],
              ),
      ),
    );
  }
}
