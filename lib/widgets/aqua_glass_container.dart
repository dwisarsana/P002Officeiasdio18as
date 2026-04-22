import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:bathroom_ai/core/constants/app_colors.dart';

/// CyberGlassContainer — futuristic glassmorphism with neon accents
class CyberGlassContainer extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool hasSheen;
  final bool isSelected;

  const CyberGlassContainer({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.borderRadius,
    this.padding,
    this.hasSheen = true,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBorderRadius = borderRadius ?? BorderRadius.circular(28);

    return ClipRRect(
      borderRadius: effectiveBorderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: width,
          height: height,
          padding: padding ?? const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: effectiveBorderRadius,
            color: isSelected 
                ? AppColors.primary.withValues(alpha: 0.1) 
                : AppColors.surfaceGlass.withValues(alpha: 0.08),
            boxShadow: [
              // Deep shadow for depth
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 40,
                spreadRadius: -5,
                offset: const Offset(0, 20),
              ),
              // Subtle glow if selected
              if (isSelected)
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
            ],
          ),
          child: Stack(
            children: [
              // Neon Border Line
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: effectiveBorderRadius,
                    border: Border.all(
                      color: isSelected 
                          ? AppColors.primary.withValues(alpha: 0.6) 
                          : Colors.white.withValues(alpha: 0.08),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                ),
              ),

              // Light Sheen Animation
              if (hasSheen)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: effectiveBorderRadius,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.03),
                          Colors.transparent,
                          Colors.white.withValues(alpha: 0.01),
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ),
              
              child,
            ],
          ),
        ),
      ),
    );
  }
}

// Compatibility Aliases
typedef AquaGlassContainer = CyberGlassContainer;
typedef FrostedTileContainer = CyberGlassContainer;
typedef VelvetGlassContainer = CyberGlassContainer;
