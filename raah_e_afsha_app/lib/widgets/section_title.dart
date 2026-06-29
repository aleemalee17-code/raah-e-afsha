// سیکشن عنوان — پوری ایپ میں ایک جیسا
import 'package:flutter/material.dart';
import '../app_theme.dart';

class SectionTitle extends StatelessWidget {
  final String title;

  /// دائیں طرف اختیاری لنک متن (مثلاً "See All")
  final String? trailing;
  final VoidCallback? onTrailingTap;

  const SectionTitle({
    super.key,
    required this.title,
    this.trailing,
    this.onTrailingTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTheme.subheading),
        if (trailing != null)
          GestureDetector(
            onTap: onTrailingTap,
            child: Text(
              trailing!,
              style: AppTheme.accentSmall,
            ),
          ),
      ],
    );
  }
}
