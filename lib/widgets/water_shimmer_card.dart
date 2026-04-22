import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:bathroom_ai/core/constants/app_colors.dart';
import 'package:bathroom_ai/widgets/aqua_glass_container.dart';

class WaterShimmerCard extends StatelessWidget {
  final double width;
  final double height;
  final Widget? child;
  final bool isLoading;

  const WaterShimmerCard({
    super.key,
    this.width = double.infinity,
    this.height = 200,
    this.child,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Shimmer.fromColors(
        baseColor: AppColors.crystalAquaBlue.withValues(alpha: 0.1),
        highlightColor: AppColors.sunlightGold.withValues(alpha: 0.2),
        period: const Duration(milliseconds: 2000),
        child: AquaGlassContainer(
          width: width,
          height: height,
          child: Container(
            color: Colors.white.withValues(alpha: 0.1),
          ),
        ),
      );
    }

    return AquaGlassContainer(
      width: width,
      height: height,
      child: child ?? const SizedBox(),
    );
  }
}
