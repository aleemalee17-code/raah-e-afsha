// ──────────────────────────────────────────────────────────────
//  PressableButton — ٹیپ پر نرم scale-down فیڈ بیک
//
//  GestureDetector کی جگہ استعمال کریں جہاں press-scale چاہیے:
//    PressableButton(onTap: () { ... }, child: myWidget)
//
//  pressedScale: دبانے پر کتنا چھوٹا ہو (default 0.94)
//  duration:     scale-down کا وقت (default 80ms)
//  reverseDuration: واپسی کا وقت (default 160ms)
// ──────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

class PressableButton extends StatefulWidget {
  final Widget         child;
  final VoidCallback?  onTap;
  final double         pressedScale;

  const PressableButton({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.94,
  });

  @override
  State<PressableButton> createState() => _PressableButtonState();
}

class _PressableButtonState extends State<PressableButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double>   _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync:           this,
      duration:        const Duration(milliseconds: 80),
      reverseDuration: const Duration(milliseconds: 160),
    );
    _scale = Tween<double>(begin: 1.0, end: widget.pressedScale).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onDown(TapDownDetails _) => _ctrl.forward();
  void _onUp(TapUpDetails _)     { _ctrl.reverse(); widget.onTap?.call(); }
  void _onCancel()               => _ctrl.reverse();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior:    HitTestBehavior.opaque,
      onTapDown:   _onDown,
      onTapUp:     _onUp,
      onTapCancel: _onCancel,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: widget.child,
      ),
    );
  }
}
