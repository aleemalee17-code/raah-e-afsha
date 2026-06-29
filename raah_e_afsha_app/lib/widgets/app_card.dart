// سفید گول کارڈ — پوری ایپ میں ایک جیسا
import 'package:flutter/material.dart';
import '../app_theme.dart';

class AppCard extends StatelessWidget {
  final Widget child;

  /// اندرونی padding — default: AppTheme.defaultPadding
  final EdgeInsetsGeometry? padding;

  /// گول کونوں کا رداس — default: AppTheme.cardRadius
  final double? radius;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ??
          const EdgeInsets.all(AppTheme.defaultPadding),
      decoration: AppTheme.cardDecoration(radius: radius),
      child: child,
    );
  }
}
