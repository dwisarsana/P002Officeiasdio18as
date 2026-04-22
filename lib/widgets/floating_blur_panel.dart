import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:bathroom_ai/core/constants/app_colors.dart';

class FloatingBlurPanel extends StatelessWidget {
  final Widget child;
  final double height;
  final VoidCallback? onClose;

  const FloatingBlurPanel({
    super.key,
    required this.child,
    this.height = 300,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: height,
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceGlass.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: AppColors.surfaceGlass,
                  width: 1.5,
                ),
              ),
              child: Column(
                children: [
                  if (onClose != null)
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: AppColors.textMain),
                        onPressed: onClose,
                      ),
                    ),
                  Expanded(child: child),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
