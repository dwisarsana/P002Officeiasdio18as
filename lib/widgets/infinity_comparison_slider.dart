import 'package:flutter/material.dart';

class InfinityComparisonSlider extends StatefulWidget {
  final Widget beforeImage;
  final Widget afterImage;
  final double height;

  const InfinityComparisonSlider({
    super.key,
    required this.beforeImage,
    required this.afterImage,
    this.height = 300,
  });

  @override
  State<InfinityComparisonSlider> createState() => _InfinityComparisonSliderState();
}

class _InfinityComparisonSliderState extends State<InfinityComparisonSlider> {
  double _splitPercent = 0.5;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          
          return GestureDetector(
            onHorizontalDragUpdate: (details) {
              setState(() {
                _splitPercent += details.delta.dx / width;
                _splitPercent = _splitPercent.clamp(0.0, 1.0);
              });
            },
            onTapDown: (details) {
               setState(() {
                _splitPercent = (details.localPosition.dx / width).clamp(0.0, 1.0);
              });
            },
            child: Stack(
              children: [
                // Background (After)
                Positioned.fill(child: widget.afterImage),
                
                // Foreground (Before - Clipped)
                ClipRect(
                  clipper: _SplitClipper(_splitPercent),
                  child: SizedBox(
                    width: width,
                    height: widget.height,
                    child: widget.beforeImage,
                  ),
                ),
                
                // Handle Line
                Positioned(
                  left: (width * _splitPercent) - 2, // Slightly thicker line
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 4,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 4,
                          offset: const Offset(1, 0),
                        ),
                      ],
                    ),
                  ),
                ),

                // Glass Pill Handle
                Positioned(
                   left: (width * _splitPercent) - 16,
                   top: (widget.height / 2) - 30,
                   child: Container(
                        width: 32,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.white.withValues(alpha: 0.2), // Semi-transparent
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.compare_arrows,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SplitClipper extends CustomClipper<Rect> {
  final double percent;

  _SplitClipper(this.percent);

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, 0, size.width * percent, size.height);
  }

  @override
  bool shouldReclip(covariant CustomClipper<Rect> oldClipper) {
    return true;
  }
}
