import 'dart:io';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:bathroom_ai/core/constants/app_colors.dart';
import 'package:bathroom_ai/replicate_nano_banana_service_multi.dart';
import 'package:bathroom_ai/src/constant.dart';
import 'package:bathroom_ai/widgets/atmospheric_background.dart';

class Stage4Transformation extends StatefulWidget {
  final File originalImage;
  final String prompt;
  final Function(String?) onComplete;

  const Stage4Transformation({
    super.key,
    required this.originalImage,
    required this.prompt,
    required this.onComplete,
  });

  @override
  State<Stage4Transformation> createState() => _Stage4TransformationState();
}

class _Stage4TransformationState extends State<Stage4Transformation>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _pulseController;
  late AnimationController _particleController;
  int _currentStep = 0;
  double _progress = 0;

  final List<TransformStep> _steps = [
    const TransformStep(
      Icons.architecture_rounded,
      "Mapping Geometry...",
      "Analyzing spatial anchors and depth",
    ),
    const TransformStep(
      Icons.layers_rounded,
      "Layering Materials...",
      "Synthesizing high-end wall textures",
    ),
    const TransformStep(
      Icons.light_mode_rounded,
      "Atmospheric Lighting...",
      "Simulating ray-traced reflections",
    ),
    const TransformStep(
      Icons.auto_awesome_rounded,
      "AI Masterpiece...",
      "Generating final design flourishes",
    ),
  ];

  @override
  void initState() {
    super.initState();

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..addListener(() {
      if (!mounted) return;
      setState(() {
        _progress = _progressController.value;
        _currentStep = (_progress * _steps.length).floor().clamp(0, _steps.length - 1);
      });
    });

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();

    _progressController.forward();
    _startGeneration();
  }

  Future<void> _startGeneration() async {
    try {
      final service = ReplicateNanoBananaService();
      final bytes = await widget.originalImage.readAsBytes();

      final resultUrl = await service.generateMultiBytes(
        images: [bytes],
        prompt: widget.prompt,
      );

      if (resultUrl != null) {
        await PremiumGate.consumeQuotaOrToken();
      }

      if (!mounted) return;

      _progressController.stop();
      setState(() {
        _progress = 1.0;
        _currentStep = _steps.length - 1;
      });

      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) widget.onComplete(resultUrl);
      });
    } catch (e) {
      debugPrint("API Error: $e");
      if (!mounted) return;
      _progressController.stop();
      widget.onComplete(null);
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    _pulseController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        const Positioned.fill(child: AtmosphericBackground()),
        
        // Background Image Faded
        Opacity(
          opacity: 0.15,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Image.file(
              widget.originalImage,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
        ),

        // Animated Particles
        AnimatedBuilder(
          animation: _particleController,
          builder: (context, _) => CustomPaint(
            size: MediaQuery.of(context).size,
            painter: _CinematicParticlePainter(
              progress: _particleController.value,
              color: AppColors.primary,
            ),
          ),
        ),

        // Main Content
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 3),

              // Orbiting Pulsar
              _buildOrbitingPulsar(),

              const SizedBox(height: 50),

              // Cinematic Step Display
              AnimatedSwitcher(
                duration: 600.ms,
                child: Column(
                  key: ValueKey(_currentStep),
                  children: [
                    Text(
                      _steps[_currentStep].title,
                      style: const TextStyle(
                        color: AppColors.textMain,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _steps[_currentStep].subtitle,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Progress Bar Cinematic
              _buildCinematicProgressBar(),

              const SizedBox(height: 16),

              Text(
                "${(_progress * 100).toInt()}%",
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),

              const Spacer(flex: 2),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOrbitingPulsar() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, _) => Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.2 * _pulseController.value),
              blurRadius: 40,
              spreadRadius: 20,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [
                    Colors.transparent,
                    AppColors.primary.withValues(alpha: 0.8),
                    Colors.transparent,
                  ],
                  transform: GradientRotation(_pulseController.value * pi * 2),
                ),
              ),
            ),
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
              child: Icon(_steps[_currentStep].icon, color: Colors.white, size: 28),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCinematicProgressBar() {
    return Container(
      height: 4,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) => AnimatedContainer(
              duration: 400.ms,
              width: constraints.maxWidth * _progress,
              decoration: BoxDecoration(
                gradient: AppColors.auroraGradient,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.5),
                    blurRadius: 10,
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

class TransformStep {
  final IconData icon;
  final String title;
  final String subtitle;
  const TransformStep(this.icon, this.title, this.subtitle);
}

class _CinematicParticlePainter extends CustomPainter {
  final double progress;
  final Color color;

  _CinematicParticlePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(123);
    final paint = Paint();

    for (int i = 0; i < 40; i++) {
      final x = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;
      final speed = 0.2 + random.nextDouble() * 0.5;
      final y = (baseY - progress * size.height * speed) % size.height;
      final radius = 0.5 + random.nextDouble() * 2;
      
      paint.color = color.withValues(alpha: 0.1 + random.nextDouble() * 0.2);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
