import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:bathroom_ai/core/constants/app_colors.dart';

/// Atmospheric Background — Cyber-Arctic Luxe ambiance
class AtmosphericBackground extends StatelessWidget {
  const AtmosphericBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base: Deep Obsidian
        Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
          ),
        ),

        // Glowing Nebula 1 — Top right — Aurora Teal
        Positioned(
          top: -200,
          right: -150,
          child: Container(
            width: 600,
            height: 600,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.15),
                  AppColors.primary.withValues(alpha: 0.05),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.4, 1.0],
              ),
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.3, 1.3),
                duration: 10.seconds,
                curve: Curves.easeInOutSine,
              )
              .move(
                begin: const Offset(0, 0),
                end: const Offset(-80, 100),
                duration: 15.seconds,
                curve: Curves.easeInOutSine,
              ),
        ),

        // Glowing Nebula 2 — Bottom left — Cyber Indigo
        Positioned(
          bottom: -150,
          left: -150,
          child: Container(
            width: 700,
            height: 700,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.accent.withValues(alpha: 0.12),
                  AppColors.accent.withValues(alpha: 0.04),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.2, 1.2),
                duration: 12.seconds,
                curve: Curves.easeInOutSine,
              )
              .move(
                begin: const Offset(0, 0),
                end: const Offset(100, -80),
                duration: 18.seconds,
                curve: Curves.easeInOutSine,
              ),
        ),

        // Subtle Grid Overlay (Tron Style)
        Opacity(
          opacity: 0.03,
          child: Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: NetworkImage('https://www.transparenttextures.com/patterns/carbon-fibre.png'),
                repeat: ImageRepeat.repeat,
              ),
            ),
          ),
        ),

        // Top Gradient Wash
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primary.withValues(alpha: 0.05),
                Colors.transparent,
              ],
              stops: const [0.0, 0.4],
            ),
          ),
        ),
      ],
    );
  }
}
