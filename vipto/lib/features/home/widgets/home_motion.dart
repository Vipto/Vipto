import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

class HomeMotion {
  HomeMotion._();

  static const Curve entrance = Cubic(0.16, 1, 0.3, 1);
  static const Curve emphasized = Cubic(0.2, 0.8, 0.2, 1);
  static const Curve press = Cubic(0.2, 0, 0, 1);

  static Duration stagger(int index, {int step = 42, int max = 360}) {
    return Duration(milliseconds: math.min(index * step, max));
  }
}

class HomeStaggerReveal extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration baseDelay;
  final double distance;
  final double startScale;
  final bool enabled;

  const HomeStaggerReveal({
    super.key,
    required this.child,
    this.index = 0,
    this.baseDelay = Duration.zero,
    this.distance = 18,
    this.startScale = 0.985,
    this.enabled = true,
  });

  @override
  State<HomeStaggerReveal> createState() => _HomeStaggerRevealState();
}

class _HomeStaggerRevealState extends State<HomeStaggerReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<double> _offset;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
      value: widget.enabled ? 0 : 1,
    );
    _buildAnimations();
    if (widget.enabled) {
      Future<void>.delayed(widget.baseDelay + HomeMotion.stagger(widget.index),
          () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void didUpdateWidget(covariant HomeStaggerReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.distance != widget.distance ||
        oldWidget.startScale != widget.startScale) {
      _buildAnimations();
    }
    if (oldWidget.child.key != widget.child.key || oldWidget.index != widget.index) {
      _controller.forward(from: widget.enabled ? 0 : 1);
    }
  }

  void _buildAnimations() {
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.72, curve: Curves.easeOutCubic),
    );
    _offset = Tween<double>(begin: widget.distance, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: HomeMotion.entrance),
    );
    _scale = Tween<double>(begin: widget.startScale, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: HomeMotion.entrance),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: Offset(0, _offset.value),
            child: Transform.scale(
              scale: _scale.value,
              alignment: Alignment.topCenter,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class HomePressable extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final BorderRadius borderRadius;
  final double pressedScale;
  final double hoverScale;
  final ValueChanged<bool>? onPressedChanged;
  final ValueChanged<bool>? onHoverChanged;

  const HomePressable({
    super.key,
    required this.child,
    required this.onTap,
    required this.borderRadius,
    this.pressedScale = 0.972,
    this.hoverScale = 1.012,
    this.onPressedChanged,
    this.onHoverChanged,
  });

  @override
  State<HomePressable> createState() => _HomePressableState();
}

class _HomePressableState extends State<HomePressable> {
  bool _pressed = false;
  bool _hovered = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
    widget.onPressedChanged?.call(value);
  }

  void _setHovered(bool value) {
    if (_hovered == value) return;
    setState(() => _hovered = value);
    widget.onHoverChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final scale = _pressed
        ? widget.pressedScale
        : (_hovered ? widget.hoverScale : 1.0);

    return MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: AnimatedScale(
        scale: scale,
        duration: const Duration(milliseconds: 170),
        curve: HomeMotion.press,
        child: Material(
          color: Colors.transparent,
          borderRadius: widget.borderRadius,
          child: InkWell(
            onTap: widget.onTap,
            onTapDown: (_) => _setPressed(true),
            onTapUp: (_) => _setPressed(false),
            onTapCancel: () => _setPressed(false),
            borderRadius: widget.borderRadius,
            splashColor: AppColorPalette.primary500.withValues(alpha: 0.06),
            highlightColor: AppColorPalette.neutral900.withValues(alpha: 0.025),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
