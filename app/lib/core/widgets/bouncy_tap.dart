import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A widget that provides a bouncy scale animation and haptic feedback on tap.
class BouncyTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onPressStart;
  final VoidCallback? onPressEnd;
  final bool invokeOnTapDown;
  final double scaleFactor;
  final Duration duration;

  const BouncyTap({
    super.key,
    required this.child,
    this.onTap,
    this.onPressStart,
    this.onPressEnd,
    this.invokeOnTapDown = false,
    this.scaleFactor = 0.95,
    this.duration = const Duration(milliseconds: 100),
  });

  @override
  State<BouncyTap> createState() => _BouncyTapState();
}

class _BouncyTapState extends State<BouncyTap> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: widget.scaleFactor).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.onTap != null || widget.onPressStart != null) {
      _controller.forward();
      HapticFeedback.lightImpact();
      widget.onPressStart?.call();
      if (widget.invokeOnTapDown) {
        widget.onTap!.call();
      }
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.onTap != null || widget.onPressEnd != null) {
      _controller.reverse();
      widget.onPressEnd?.call();
    }
  }

  void _handleTapCancel() {
    if (widget.onTap != null || widget.onPressEnd != null) {
      _controller.reverse();
      widget.onPressEnd?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: widget.invokeOnTapDown ? null : widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}
