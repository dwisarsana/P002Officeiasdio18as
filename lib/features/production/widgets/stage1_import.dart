import 'dart:io';
import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:bathroom_ai/core/constants/app_colors.dart';
import 'package:bathroom_ai/widgets/wave_animated_button.dart';
import 'package:bathroom_ai/widgets/aqua_glass_container.dart';

class Stage1Import extends StatefulWidget {
  final VoidCallback onNext;
  final Function(File) onImagePicked;

  const Stage1Import({
    super.key,
    required this.onNext,
    required this.onImagePicked,
  });

  @override
  State<Stage1Import> createState() => _Stage1ImportState();
}

class _Stage1ImportState extends State<Stage1Import>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _scanController;
  bool _isAnalyzing = false;
  bool _imageSelected = false;
  File? _pickedImage;
  final List<String> _detectedFeatures = [];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scanController.dispose();
    super.dispose();
  }

  Future<void> _onImageSourceSelected(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);

    if (image == null) return;

    HapticFeedback.mediumImpact();
    setState(() {
      _pickedImage = File(image.path);
      _isAnalyzing = true;
      _imageSelected = false;
      _detectedFeatures.clear();
    });

    _scanController.repeat();

    // Visual analysis delay
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _detectedFeatures.add("Global geometry scanned"));
    });
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _imageSelected = true;
          _detectedFeatures.add("Space ready for Studio");
        });
        _scanController.stop();
        HapticFeedback.heavyImpact();
        widget.onImagePicked(_pickedImage!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Upload Your\nSpace",
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: AppColors.textMain,
              height: 1.1,
              letterSpacing: -1,
            ),
          ).animate().fadeIn().moveY(begin: -15, end: 0),

          const SizedBox(height: 12),

          Text(
            "Capture or select an image of your bathroom to begin the AI transformation.",
            style: TextStyle(
              color: AppColors.textMain.withValues(alpha: 0.5),
              fontSize: 15,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ).animate().fadeIn(delay: 200.ms),

          const SizedBox(height: 32),

          // Upload/Action Area
          _buildUploadContainer()
              .animate()
              .fadeIn(delay: 400.ms)
              .scale(begin: const Offset(0.95, 0.95)),

          const SizedBox(height: 32),

          // Source Selection (only if not selected)
          if (!_imageSelected && !_isAnalyzing)
            Row(
              children: [
                Expanded(
                  child: _ImageSourceOption(
                    icon: Icons.camera_alt_rounded,
                    label: "Camera",
                    subtitle: "Fast capture",
                    color: AppColors.crystalAquaBlue,
                    onTap: () => _onImageSourceSelected(ImageSource.camera),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _ImageSourceOption(
                    icon: Icons.photo_library_rounded,
                    label: "Gallery",
                    subtitle: "Studio picks",
                    color: const Color(0xFF8B5CF6),
                    onTap: () => _onImageSourceSelected(ImageSource.gallery),
                  ),
                ),
              ],
            ).animate().fadeIn(delay: 500.ms).moveY(begin: 20, end: 0),

          if (_imageSelected)
            Column(
              children: [
                AquaGlassContainer(
                  padding: const EdgeInsets.all(16),
                  borderRadius: BorderRadius.circular(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.auto_awesome_rounded, color: AppColors.success, size: 20),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Analysis Successful",
                              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.textMain),
                            ),
                            Text(
                              "Detected ${_detectedFeatures.length} spatial points",
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn().moveY(begin: 10, end: 0),

                const SizedBox(height: 24),

                WaveAnimatedButton(
                  text: "Proceed to Design",
                  icon: Icons.arrow_forward_rounded,
                  onTap: widget.onNext,
                ).animate().fadeIn(delay: 200.ms).moveY(begin: 20, end: 0),
              ],
            ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildUploadContainer() {
    return AspectRatio(
      aspectRatio: 1,
      child: AquaGlassContainer(
        padding: EdgeInsets.zero,
        borderRadius: BorderRadius.circular(32),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: _isAnalyzing
              ? _buildAnalyzingState()
              : _imageSelected
              ? _buildAnalyzedState()
              : _buildEmptyState(),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return GestureDetector(
      onTap: () => _onImageSourceSelected(ImageSource.gallery),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Transform.scale(
                scale: 1.0 + 0.05 * sin(_pulseController.value * pi * 2),
                child: child,
              );
            },
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.1),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2), width: 1.5),
              ),
              child: const Icon(Icons.add_photo_alternate_rounded, size: 48, color: AppColors.primary),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "Select Room Image",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.textMain, letterSpacing: -0.5),
          ),
          const SizedBox(height: 8),
          Text(
            "Tap to browse your visionary library",
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyzingState() {
    return Stack(
      children: [
        if (_pickedImage != null)
          Image.file(_pickedImage!, fit: BoxFit.cover, width: double.infinity, height: double.infinity),
        Container(color: Colors.black.withValues(alpha: 0.4)),
        AnimatedBuilder(
          animation: _scanController,
          builder: (context, _) {
            return Positioned(
              top: _scanController.value * 400,
              left: 0,
              right: 0,
              child: Container(
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppColors.primary.withValues(alpha: 0.4),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CupertinoActivityIndicator(color: AppColors.primary, radius: 15),
              const SizedBox(height: 16),
              const Text(
                "DECODING SPACE",
                style: TextStyle(color: AppColors.textMain, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyzedState() {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_pickedImage != null)
          Image.file(_pickedImage!, fit: BoxFit.cover),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black.withValues(alpha: 0.6)],
            ),
          ),
        ),
        Positioned(
          top: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
            child: const Icon(Icons.check_rounded, color: Colors.white, size: 20),
          ).animate().scale(curve: Curves.easeOutBack),
        ),
        Positioned(
          bottom: 20,
          left: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("SCAN COMPLETE", style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1)),
              const Text("Geometry Integrated", style: TextStyle(color: AppColors.textMain, fontWeight: FontWeight.w900, fontSize: 18)),
            ],
          ),
        ),
      ],
    );
  }
}

class _ImageSourceOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ImageSourceOption({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AquaGlassContainer(
        padding: const EdgeInsets.all(20),
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 16),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.textMain)),
            Text(subtitle, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
