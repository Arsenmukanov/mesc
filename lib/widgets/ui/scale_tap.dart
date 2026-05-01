import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Quick tap feedback — scale 0.97, short duration.
class ScaleTap extends StatefulWidget {
  const ScaleTap({
    super.key,
    required this.child,
    required this.onTap,
    this.minScale = 0.97,
    this.haptics = true,
  });

  final Widget child;
  final VoidCallback onTap;
  final double minScale;
  final bool haptics;

  @override
  State<ScaleTap> createState() => _ScaleTapState();
}

class _ScaleTapState extends State<ScaleTap> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 85),
    reverseDuration: const Duration(milliseconds: 110),
  );

  late final Animation<double> _t = CurvedAnimation(parent: _c, curve: Curves.easeOut);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        if (widget.haptics) HapticFeedback.lightImpact();
        _c.forward();
      },
      onTapCancel: () => _c.reverse(),
      onTapUp: (_) => _c.reverse(),
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _t,
        builder: (context, child) {
          final s = 1 - (1 - widget.minScale) * _t.value;
          return Transform.scale(scale: s, child: child);
        },
        child: widget.child,
      ),
    );
  }
}
