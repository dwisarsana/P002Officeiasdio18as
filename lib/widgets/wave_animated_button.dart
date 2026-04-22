// lib/widgets/wave_animated_button.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bathroom_ai/core/constants/app_colors.dart';

class WaveAnimatedButton extends StatefulWidget {
  final String text;
  final VoidCallback onTap;
  final bool isFloating;
  final IconData? icon;
  final bool isOutlined;
  final double? width;
  final Color? color;

  const WaveAnimatedButton({
    super.key,
    required this.text,
    required this.onTap,
    this.isFloating = false,
    this.icon,
    this.isOutlined = false,
    this.width,
    this.color,
  });

  @override
  State<WaveAnimatedButton> createState() => _WaveAnimatedButtonState();
}

class _WaveAnimatedButtonState extends State<WaveAnimatedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _controller.forward();
    HapticFeedback.mediumImpact();
  }

  void _onTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _controller.reverse();
    widget.onTap();
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.color ?? AppColors.primary;

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: widget.width ?? double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
          decoration: BoxDecoration(
            gradient: widget.isOutlined
                ? null
                : LinearGradient(
                    colors: [
                      baseColor,
                      AppColors.accent,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            color: widget.isOutlined ? Colors.transparent : null,
            borderRadius: BorderRadius.circular(20),
            border: widget.isOutlined
                ? Border.all(color: baseColor.withValues(alpha: 0.5), width: 1.5)
                : null,
            boxShadow: widget.isOutlined
                ? null
                : [
                    // Primary Glow
                    BoxShadow(
                      color: baseColor.withValues(alpha: _isPressed ? 0.3 : 0.4),
                      blurRadius: _isPressed ? 15 : 30,
                      offset: Offset(0, _isPressed ? 4 : 12),
                    ),
                    // Sharp Inner Light
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.1),
                      blurRadius: 10,
                      spreadRadius: -5,
                      offset: const Offset(0, -2),
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(
                  widget.icon,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 12),
              ],
              Flexible(
                child: Text(
                  widget.text.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
