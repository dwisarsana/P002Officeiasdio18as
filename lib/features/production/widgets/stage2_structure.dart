import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vector_math/vector_math_64.dart' show Vector3;
import 'package:bathroom_ai/core/constants/app_colors.dart';
import 'package:bathroom_ai/mock/mock_bathroom_styles.dart';
import 'package:bathroom_ai/widgets/aqua_glass_container.dart';
import 'dart:ui';

class Stage2Structure extends StatefulWidget {
  final Function(BathroomStyle) onSelect;
  const Stage2Structure({super.key, required this.onSelect});

  @override
  State<Stage2Structure> createState() => _Stage2StructureState();
}

class _Stage2StructureState extends State<Stage2Structure> {
  late PageController _pageController;
  double _currentPageValue = 0;

  final List<RoomFeature> _roomFeatures = [
    const RoomFeature(Icons.straighten, "Bespoke Scale"),
    const RoomFeature(Icons.auto_awesome_rounded, "AI Optimized"),
    const RoomFeature(Icons.grid_view_rounded, "Spatial Fit"),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.8)
      ..addListener(() {
        setState(() {
          _currentPageValue = _pageController.page ?? 0;
        });
      });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Select Your\nConceptual Style",
                style: TextStyle(
                  color: AppColors.textMain,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                  letterSpacing: -0.5,
                ),
              ).animate().fadeIn().moveY(begin: -15, end: 0),

              const SizedBox(height: 12),

              Text(
                "Choose a fundamental aesthetic to guide the AI.",
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ).animate().fadeIn(delay: 150.ms),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Carousel
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: mockBathroomStyles.length,
            itemBuilder: (context, index) {
              final style = mockBathroomStyles[index];
              final difference = index - _currentPageValue;
              final scale = 1.0 - (difference.abs() * 0.1).clamp(0.0, 0.15);
              final opacity = 1.0 - (difference.abs() * 0.4).clamp(0.0, 0.5);

              return Transform.scale(
                scale: scale,
                child: Opacity(
                  opacity: opacity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        widget.onSelect(style);
                      },
                      child: _buildBathroomCard(style, index),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // Indicators
        Center(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 40),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(mockBathroomStyles.length, (index) {
                final isCurrent = (index - _currentPageValue).abs() < 0.5;
                return AnimatedContainer(
                  duration: 300.ms,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: isCurrent ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: isCurrent ? AppColors.primary : AppColors.textMuted.withValues(alpha: 0.3),
                    boxShadow: isCurrent ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.4), blurRadius: 10)] : [],
                  ),
                );
              }),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBathroomCard(BathroomStyle style, int index) {
    final cardColors = [
      const Color(0xFF0EA5E9),
      const Color(0xFF8B5CF6),
      const Color(0xFF10B981),
      const Color(0xFFF59E0B),
      const Color(0xFF6366F1),
    ];
    final color = cardColors[index % cardColors.length];

    return AquaGlassContainer(
      padding: EdgeInsets.zero,
      borderRadius: BorderRadius.circular(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 6,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                  child: Image.asset(
                    style.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: Colors.white10, child: const Icon(Icons.palette_rounded, color: Colors.white24, size: 48)),
                  ),
                ),
                // Gradient Overlays
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.3),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.5),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 20,
                  left: 20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
                    child: Text(
                      style.name.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    style.description,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4, fontWeight: FontWeight.w500),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  Row(
                    children: _roomFeatures.map((f) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Icon(f.icon, size: 16, color: AppColors.textMuted),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("SELECT STYLE", style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1.5)),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, color: AppColors.primary, size: 18),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RoomFeature {
  final IconData icon;
  final String label;
  const RoomFeature(this.icon, this.label);
}
