import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Lightweight staggered entrance animation for grid/list tiles.
class AnimatedAppear extends StatefulWidget {
  const AnimatedAppear({
    super.key,
    required this.index,
    required this.child,
    this.baseDelay = const Duration(milliseconds: 35),
    this.duration = const Duration(milliseconds: 420),
  });

  final int index;
  final Widget child;
  final Duration baseDelay;
  final Duration duration;

  @override
  State<AnimatedAppear> createState() => _AnimatedAppearState();
}

class _AnimatedAppearState extends State<AnimatedAppear>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: widget.duration);
    final delayMs = math.min(widget.index * widget.baseDelay.inMilliseconds, 280);
    Future<void>.delayed(Duration(milliseconds: delayMs), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        return Opacity(
          opacity: curved.value,
          child: Transform.translate(
            offset: Offset(0, (1 - curved.value) * 14),
            child: widget.child,
          ),
        );
      },
    );
  }
}
