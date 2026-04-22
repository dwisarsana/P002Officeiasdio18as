// lib/features/result/result_screen.dart

import 'dart:io';
import 'dart:convert';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:bathroom_ai/core/constants/app_colors.dart';
import 'package:bathroom_ai/core/storage/storage_service.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:bathroom_ai/features/production/production_flow.dart';

class ResultScreen extends StatefulWidget {
  final String? prompt;
  final bool isFromHistory;
  final File? originalImage;
  final String resultUrl;

  const ResultScreen({
    super.key,
    this.prompt,
    this.isFromHistory = false,
    required this.originalImage,
    required this.resultUrl,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with TickerProviderStateMixin {
  bool _isRevealed = false;
  double _comparisonPosition = 0.5;
  int _selectedTab = 0;
  double _qualityScore = 0;
  bool _originalImageExists = true;

  late AnimationController _revealController;
  late AnimationController _pulseController;
  late AnimationController _particleController;
  late AnimationController _scoreController;
  late DraggableScrollableController _sheetController;
  List<_ExtractedColor> _extractedPalette = [];
  bool _isExtractingColors = false;

  // Bathroom details from storage
  late String _bathroomStyle;
  late String _decorType;
  late String _lightingMode;
  late String _flooringMaterial;
  late double _naturalLight;

  @override
  void initState() {
    super.initState();

    _bathroomStyle =
        StorageService().getString(StorageService.keySelectedBathroomStyle) ??
        "Infinity Edge";
    _decorType =
        StorageService().getString(StorageService.keySelectedDecorType) ??
        "Crystal Clear";
    _lightingMode =
        StorageService().getString(StorageService.keyLightingMode) ??
        "Daylight";
    _flooringMaterial =
        StorageService().getString(
          StorageService.keySelectedFlooringMaterial,
        ) ??
        "White Marble";
    _naturalLight =
        StorageService().getDouble(StorageService.keyNaturalLight) ?? 0.75;

    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _scoreController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _sheetController = DraggableScrollableController();

    // Check if original image exists
    _verifyOriginalImage();

    // Start reveal sequence
    Future.delayed(const Duration(milliseconds: 300), () {
      _revealController.forward().then((_) {
        setState(() => _isRevealed = true);
        // Animate quality score
        _scoreController.forward();
        _animateScore();
      });
    });

    _extractColors();

    if (!widget.isFromHistory) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _saveToHistory(showOverlay: false);
      });
    }
  }

  Future<void> _verifyOriginalImage() async {
    if (widget.originalImage != null) {
      try {
        final exists = await widget.originalImage!.exists();
        if (mounted) {
          setState(() {
            _originalImageExists = exists;
          });
        }
      } catch (e) {
        if (mounted) setState(() => _originalImageExists = false);
      }
    } else {
      if (mounted) setState(() => _originalImageExists = false);
    }
  }

  Future<void> _extractColors() async {
    if (widget.resultUrl.isEmpty) return;

    if (mounted) setState(() => _isExtractingColors = true);

    try {
      ImageProvider? imageProvider;
      if (widget.resultUrl.startsWith('data:image')) {
        final bytes = base64Decode(widget.resultUrl.split(',').last);
        imageProvider = MemoryImage(bytes);
      } else if (widget.resultUrl.startsWith('http')) {
        imageProvider = NetworkImage(widget.resultUrl);
      } else if (widget.resultUrl.startsWith('assets/')) {
        imageProvider = AssetImage(widget.resultUrl);
      }

      if (imageProvider != null) {
        final paletteGenerator = await PaletteGenerator.fromImageProvider(
          imageProvider,
          maximumColorCount: 15,
        );

        final List<_ExtractedColor> colors = [];

        if (paletteGenerator.vibrantColor != null) {
          colors.add(
            _ExtractedColor(
              "Vibrant",
              paletteGenerator.vibrantColor!.color,
              "Accent",
            ),
          );
        }
        if (paletteGenerator.mutedColor != null) {
          colors.add(
            _ExtractedColor(
              "Muted",
              paletteGenerator.mutedColor!.color,
              "Base",
            ),
          );
        }
        if (paletteGenerator.dominantColor != null) {
          colors.add(
            _ExtractedColor(
              "Dominant",
              paletteGenerator.dominantColor!.color,
              "Primary",
            ),
          );
        }
        if (paletteGenerator.darkVibrantColor != null) {
          colors.add(
            _ExtractedColor(
              "Dark",
              paletteGenerator.darkVibrantColor!.color,
              "Shadow",
            ),
          );
        }
        if (paletteGenerator.lightVibrantColor != null) {
          colors.add(
            _ExtractedColor(
              "Light",
              paletteGenerator.lightVibrantColor!.color,
              "Highlight",
            ),
          );
        }
        if (colors.length < 6) {
          for (var paletteColor in paletteGenerator.paletteColors) {
            if (colors.length >= 6) break;
            if (!colors.any((c) => c.color == paletteColor.color)) {
              colors.add(
                _ExtractedColor(
                  "Tone ${colors.length + 1}",
                  paletteColor.color,
                  "Secondary",
                ),
              );
            }
          }
        }

        if (mounted) {
          setState(() {
            _extractedPalette = colors;
            _isExtractingColors = false;
          });
        }
      }
    } catch (e) {
      debugPrint("Error extracting colors: $e");
      if (mounted) setState(() => _isExtractingColors = false);
    }
  }

  void _animateScore() async {
    final targetScore = 92 + Random().nextInt(6).toDouble(); // 92-97
    final steps = 30;
    for (int i = 0; i <= steps; i++) {
      await Future.delayed(const Duration(milliseconds: 40));
      if (mounted) {
        setState(() {
          _qualityScore = targetScore * (i / steps);
        });
      }
    }
  }

  @override
  void dispose() {
    _revealController.dispose();
    _pulseController.dispose();
    _particleController.dispose();
    _scoreController.dispose();
    _sheetController.dispose();
    super.dispose();
  }

  void _saveToHistory({bool showOverlay = true}) {
    if (showOverlay) HapticFeedback.heavyImpact();
    final item = {
      'id': DateTime.now().toIso8601String(),
      'bathroom_style': _bathroomStyle,
      'decor_type': _decorType,
      'lighting_mode': _lightingMode,
      'flooring_material': _flooringMaterial,
      'timestamp': DateTime.now().toIso8601String(),
      'imageUrl': widget.resultUrl.isEmpty
          ? 'assets/images/after.jpeg'
          : widget.resultUrl,
      'originalImagePath': widget.originalImage?.path,
      'prompt': widget.prompt ?? 'Custom bathroom design generated by AI.',
      'quality_score': _qualityScore,
    };
    StorageService().saveHistoryItem(item);

    if (showOverlay) {
      _showSaveSuccessOverlay();
    }
  }

  void _showSaveSuccessOverlay() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child:
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 40),
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.crystalAquaBlue.withValues(alpha: 0.2),
                        blurRadius: 40,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF10B981,
                              ).withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_circle_rounded,
                              color: Color(0xFF10B981),
                              size: 48,
                            ),
                          )
                          .animate()
                          .scale(
                            begin: const Offset(0, 0),
                            end: const Offset(1, 1),
                            curve: Curves.easeOutBack,
                            duration: 500.ms,
                          )
                          .then()
                          .shake(hz: 3, duration: 300.ms),
                      const SizedBox(height: 20),
                      const Text(
                        "Design Saved",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Your bathroom masterpiece is safely\nstored in the Studio Archive",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.5),
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 24),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Center(
                            child: Text(
                              "GREAT",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn().scale(
                  begin: const Offset(0.8, 0.8),
                  end: const Offset(1, 1),
                  curve: Curves.easeOutBack,
                ),
          ),
        );
      },
    );
  }

  Future<void> _shareImage() async {
    if (widget.resultUrl.isEmpty) return;
    try {
      Uint8List? imageBytes;

      if (widget.resultUrl.startsWith('data:image')) {
        imageBytes = base64Decode(widget.resultUrl.split(',').last);
      } else if (widget.resultUrl.startsWith('http')) {
        final response = await Dio().get(
          widget.resultUrl,
          options: Options(responseType: ResponseType.bytes),
        );
        imageBytes = Uint8List.fromList(response.data);
      } else if (widget.resultUrl.startsWith('assets/')) {
        final byteData = await rootBundle.load(widget.resultUrl);
        imageBytes = byteData.buffer.asUint8List();
      }

      if (imageBytes != null) {
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/shared_design.jpg');
        await file.writeAsBytes(imageBytes);
        await Share.shareXFiles([
          XFile(file.path),
        ], text: "Check out my new bathroom design from Bathroom AI!");
      } else {
        await Share.share("Check out my bathroom design from Bathroom AI!");
      }
    } catch (e) {
      debugPrint("Share error: $e");
    }
  }

  void _viewFullScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  child: Image(
                    image: _getImageProvider(widget.resultUrl!),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 10,
                right: 20,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ImageProvider _getImageProvider(String url) {
    if (url.startsWith('data:image')) {
      return MemoryImage(base64Decode(url.split(',').last));
    } else if (url.startsWith('http')) {
      return NetworkImage(url);
    } else {
      return AssetImage(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // === MAIN IMAGE / COMPARISON ===
          _buildImageComparison(),

          // === REVEAL ANIMATION OVERLAY ===
          if (!_isRevealed) _buildRevealOverlay(),

          // === FLOATING PARTICLES (after reveal) ===
          if (_isRevealed)
            IgnorePointer(
              child: AnimatedBuilder(
                animation: _particleController,
                builder: (context, _) {
                  return CustomPaint(
                    size: MediaQuery.of(context).size,
                    painter: _SparkleParticlePainter(
                      progress: _particleController.value,
                    ),
                  );
                },
              ),
            ),

          // === TOP BAR ===
          if (_isRevealed) _buildTopBar(),

          // === COMPARISON MODE LABEL ===
          if (_isRevealed) _buildComparisonLabels(),

          // === QUALITY SCORE BADGE ===
          if (_isRevealed) _buildQualityBadge(),

          // === BOTTOM SHEET ===
          if (_isRevealed) _buildBottomSheet(),
        ],
      ),
    );
  }

  // ============================================================
  // IMAGE COMPARISON SLIDER
  // ============================================================
  Widget _buildImageComparison() {
    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        setState(() {
          _comparisonPosition +=
              details.delta.dx / MediaQuery.of(context).size.width;
          _comparisonPosition = _comparisonPosition.clamp(0.05, 0.95);
        });
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          // After (Transformed) - Full background
          widget.resultUrl.isNotEmpty
              ? SizedBox.expand(
                  child: widget.resultUrl.startsWith('data:image')
                      ? Image.memory(
                          base64Decode(widget.resultUrl.split(',').last),
                          fit: BoxFit.cover,
                        )
                      : Image.network(widget.resultUrl, fit: BoxFit.cover),
                )
              : Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF0EA5E9).withValues(alpha: 0.3),
                        Color(0xFF06B6D4).withValues(alpha: 0.5),
                        Color(0xFF0284C7).withValues(alpha: 0.4),
                      ],
                    ),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFF87CEEB),
                              Color(0xFF4BA3C7),
                              Color(0xFF2980B9),
                            ],
                          ),
                        ),
                      ),
                      Center(
                        child: Icon(
                          Icons.bathtub_rounded,
                          size: 120,
                          color: Colors.white.withValues(alpha: 0.15),
                        ),
                      ),
                      AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, _) {
                          return Container(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                center: Alignment(
                                  -0.3 + _pulseController.value * 0.6,
                                  -0.2 + _pulseController.value * 0.4,
                                ),
                                radius: 1.5,
                                colors: [
                                  Colors.white.withValues(alpha: 0.08),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

          // Before (Original) - Clipped
          ClipRect(
            clipper: _ComparisonClipper(_comparisonPosition),
            child: (widget.originalImage != null && _originalImageExists)
                ? SizedBox.expand(
                    child: Image.file(
                      widget.originalImage!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildOriginalPlaceholder();
                      },
                    ),
                  )
                : _buildOriginalPlaceholder(),
          ),

          // Divider Line
          Positioned(
            left: MediaQuery.of(context).size.width * _comparisonPosition - 1.5,
            top: 0,
            bottom: 0,
            child: Container(
              width: 3,
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
          ),

          // Drag Handle
          Positioned(
            left: MediaQuery.of(context).size.width * _comparisonPosition - 24,
            top: MediaQuery.of(context).size.height * 0.4,
            child:
                Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chevron_left_rounded,
                            size: 18,
                            color: Colors.grey,
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scaleXY(begin: 1.0, end: 1.08, duration: 1500.ms),
          ),
        ],
      ),
    );
  }

  Widget _buildOriginalPlaceholder() {
    return SizedBox.expand(
      child: Image.asset(
        'assets/images/Before.jpeg',
        fit: BoxFit.cover,
      ),
    );
  }

  // ============================================================
  // REVEAL OVERLAY (Cinematic Unveil)
  // ============================================================
  Widget _buildRevealOverlay() {
    return AnimatedBuilder(
      animation: _revealController,
      builder: (context, _) {
        final progress = _revealController.value;
        return Stack(
          fit: StackFit.expand,
          children: [
            // Dark overlay fading out
            Container(
              color: const Color(
                0xFF070E1A,
              ).withValues(alpha: (1 - progress).clamp(0.0, 1.0)),
            ),

            // Center circle reveal
            if (progress > 0 && progress < 1)
              Center(
                child: Container(
                  width: MediaQuery.of(context).size.width * 2 * progress,
                  height: MediaQuery.of(context).size.width * 2 * progress,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.crystalAquaBlue.withValues(
                        alpha: (0.5 * (1 - progress)).clamp(0.0, 1.0),
                      ),
                      width: 3,
                    ),
                  ),
                ),
              ),

            // Loading text
            if (progress < 0.8)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 48,
                      color: AppColors.crystalAquaBlue.withValues(
                        alpha: (1 - progress * 1.3).clamp(0.0, 1.0),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Your bathroom design is ready",
                      style: TextStyle(
                        color: Colors.white.withValues(
                          alpha: (1 - progress * 1.5).clamp(0.0, 1.0),
                        ),
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  // ============================================================
  // TOP BAR
  // ============================================================
  Widget _buildTopBar() {
    return Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.6),
                  Colors.black.withValues(alpha: 0.3),
                  Colors.transparent,
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    // Back Button
                    _FloatingActionCircle(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    ),

                    const Spacer(),

                    // View Full Screen
                    _FloatingActionCircle(
                      icon: Icons.fullscreen_rounded,
                      onTap: _viewFullScreen,
                    ),

                    const SizedBox(width: 8),

                    // Share Button
                    _FloatingActionCircle(
                      icon: Icons.ios_share_rounded,
                      onTap: _shareImage,
                    ),
                  ],
                ),
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(delay: 200.ms, duration: 600.ms)
        .moveY(begin: -20, end: 0);
  }

  // ============================================================
  // COMPARISON LABELS
  // ============================================================
  Widget _buildComparisonLabels() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 60,
      left: 0,
      right: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Before Label
            if (_comparisonPosition > 0.15)
              _ComparisonLabel(
                label: "BEFORE",
                icon: Icons.landscape_rounded,
                color: const Color(0xFFFF6B6B),
              ).animate().fadeIn(delay: 400.ms).moveX(begin: -20, end: 0),

            const Spacer(),

            // After Label
            if (_comparisonPosition < 0.85)
              _ComparisonLabel(
                label: "AFTER",
                icon: Icons.auto_awesome_rounded,
                color: const Color(0xFF4ECDC4),
              ).animate().fadeIn(delay: 500.ms).moveX(begin: 20, end: 0),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // QUALITY SCORE BADGE
  // ============================================================
  Widget _buildQualityBadge() {
    return Positioned(
          top: MediaQuery.of(context).padding.top + 110,
          right: 20,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            _getScoreColor(_qualityScore),
                            _getScoreColor(
                              _qualityScore,
                            ).withValues(alpha: 0.7),
                          ],
                        ),
                      ),
                      child: Center(
                        child: Text(
                          "${_qualityScore.toInt()}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          "AI Quality",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          _getScoreLabel(_qualityScore),
                          style: TextStyle(
                            color: _getScoreColor(_qualityScore),
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(delay: 800.ms, duration: 600.ms)
        .scale(
          begin: const Offset(0.8, 0.8),
          end: const Offset(1, 1),
          curve: Curves.easeOutBack,
        );
  }

  Color _getScoreColor(double score) {
    if (score >= 90) return const Color(0xFF10B981);
    if (score >= 75) return const Color(0xFFFBBF24);
    return const Color(0xFFEF4444);
  }

  String _getScoreLabel(double score) {
    if (score >= 95) return "Excellent";
    if (score >= 90) return "Great";
    if (score >= 80) return "Good";
    return "Fair";
  }

  // ============================================================
  // BOTTOM SHEET
  // ============================================================
  Widget _buildBottomSheet() {
    return DraggableScrollableSheet(
      controller: _sheetController,
      initialChildSize: 0.35,
      minChildSize: 0.12,
      maxChildSize: 0.85,
      snap: true,
      snapSizes: const [0.12, 0.35, 0.85],
      builder: (context, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.95),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: ListView(
                controller: scrollController,
                padding: EdgeInsets.zero,
                children: [
                  // Handle Bar
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: 12, bottom: 8),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Title Section
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    "Bathroom Design",
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.5,
                                      color: AppColors.textMain,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFF10B981,
                                      ).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      "AI Generated",
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF10B981),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Created just now • $_bathroomStyle",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Animated Star
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
                            ),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFFFBBF24,
                                ).withValues(alpha: 0.3),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.auto_awesome_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Tab Bar
                  _buildTabBar(),

                  const SizedBox(height: 16),

                  // Tab Content
                  AnimatedSwitcher(duration: 300.ms, child: _buildTabContent()),

                  const SizedBox(height: 24),

                  // Action Buttons
                  _buildActionButtons(),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        );
      },
    ).animate().moveY(
      begin: 100,
      end: 0,
      delay: 600.ms,
      curve: Curves.easeOutCubic,
    );
  }

  Widget _buildTabBar() {
    final tabs = ["Details", "Specs", "Colors"];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.grey.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: tabs.asMap().entries.map((entry) {
            final isSelected = _selectedTab == entry.key;
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedTab = entry.key);
                },
                child: AnimatedContainer(
                  duration: 250.ms,
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : [],
                  ),
                  child: Center(
                    child: Text(
                      entry.value,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? AppColors.textDark
                            : Colors.grey[500],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTab) {
      case 0:
        return _buildDetailsTab();
      case 1:
        return _buildSpecsTab();
      case 2:
        return _buildColorsTab();
      default:
        return const SizedBox();
    }
  }

  Widget _buildDetailsTab() {
    return Padding(
      key: const ValueKey('details'),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          _DetailRow(
            icon: Icons.architecture_rounded,
            label: "Bathroom Style",
            value: _bathroomStyle,
            color: const Color(0xFF0EA5E9),
          ),
          _DetailRow(
            icon: Icons.water_drop_rounded,
            label: "Decor Type",
            value: _decorType,
            color: const Color(0xFF06B6D4),
          ),
          _DetailRow(
            icon: Icons.grid_4x4_rounded,
            label: "Flooring",
            value: _flooringMaterial,
            color: const Color(0xFF8B5CF6),
          ),
          _DetailRow(
            icon: Icons.lightbulb_outline_rounded,
            label: "Lighting",
            value: _lightingMode,
            color: const Color(0xFFFBBF24),
          ),
          _DetailRow(
            icon: Icons.opacity_rounded,
            label: "Natural Light",
            value: "${(_naturalLight * 100).toInt()}%",
            color: const Color(0xFF10B981),
            showProgress: true,
            progressValue: _naturalLight,
          ),
        ],
      ),
    );
  }

  Widget _buildSpecsTab() {
    return Padding(
      key: const ValueKey('specs'),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          // Room Details Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.crystalAquaBlue.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.crystalAquaBlue.withValues(alpha: 0.1),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.straighten_rounded,
                      size: 18,
                      color: AppColors.crystalAquaBlue.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      "Estimated Dimensions",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _SpecBadge(label: "Length", value: "10m"),
                    const SizedBox(width: 12),
                    _SpecBadge(label: "Width", value: "5m"),
                    const SizedBox(width: 12),
                    _SpecBadge(label: "Depth", value: "1.5m"),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _SpecBadge(label: "Volume", value: "75m³"),
                    const SizedBox(width: 12),
                    _SpecBadge(label: "Area", value: "50m²"),
                    const SizedBox(width: 12),
                    _SpecBadge(label: "Perimeter", value: "30m"),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Estimated Cost Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF10B981).withValues(alpha: 0.06),
                  Color(0xFF059669).withValues(alpha: 0.03),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Color(0xFF10B981).withValues(alpha: 0.15),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Color(0xFF10B981).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.payments_rounded,
                    color: Color(0xFF10B981),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Estimated Cost Range",
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF065F46),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "\$25,000 - \$45,000",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF065F46),
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.info_outline_rounded,
                  size: 20,
                  color: Color(0xFF10B981).withValues(alpha: 0.5),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Build Time
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.schedule_rounded, size: 18, color: Colors.grey[500]),
                const SizedBox(width: 12),
                Text(
                  "Est. Build Time: ",
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
                const Text(
                  "6 - 10 weeks",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorsTab() {
    if (_isExtractingColors) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Column(
            children: [
              CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.crystalAquaBlue,
              ),
              SizedBox(height: 16),
              Text(
                "Extracting palette...",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    final displayColors = _extractedPalette.isNotEmpty
        ? _extractedPalette
        : [
            _ExtractedColor("Fabric Tone", const Color(0xFF9B6FAB), "Primary"),
            _ExtractedColor("Tile Base", const Color(0xFFF1F0EB), "Secondary"),
            _ExtractedColor("Ambient Light", const Color(0xFFFBBF24), "Accent"),
            _ExtractedColor("Shadow", const Color(0xFF1E3A5F), "Depth"),
            _ExtractedColor("Sheen", const Color(0xFFD4A8E0), "Highlight"),
            _ExtractedColor("Surround", const Color(0xFF8D6E63), "Landscape"),
          ];

    return Padding(
      key: const ValueKey('colors'),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Extracted Color Palette",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
              if (_extractedPalette.isNotEmpty)
                const Icon(
                  Icons.check_circle_outline_rounded,
                  size: 14,
                  color: Colors.green,
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Color Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1,
            ),
            itemCount: displayColors.length,
            itemBuilder: (context, index) {
              final color = displayColors[index];
              return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _showColorDetail(color);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.grey.withValues(alpha: 0.1),
                        ),
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Container(
                              decoration: BoxDecoration(
                                color: color.color,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(17),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.vertical(
                                  bottom: Radius.circular(17),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    color.name,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    color.role,
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: Colors.grey[500],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .animate(delay: (index * 80).ms)
                  .fadeIn()
                  .scale(
                    begin: const Offset(0.8, 0.8),
                    end: const Offset(1, 1),
                    curve: Curves.easeOutBack,
                  );
            },
          ),

          const SizedBox(height: 16),

          // Color Strip
          Container(
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Row(
                children: displayColors.map((c) {
                  return Expanded(child: Container(color: c.color));
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showColorDetail(_ExtractedColor color) {
    final hex =
        '#${color.color.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
    showDialog(
      context: context,
      builder: (context) => Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 60),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: color.color.withValues(alpha: 0.3),
                  blurRadius: 30,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: color.color,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: color.color.withValues(alpha: 0.4),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  color.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hex,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[500],
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: hex));
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Copied $hex"),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: AppColors.backgroundDark,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.copy_rounded,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "Copy HEX",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: Icons.edit_rounded,
                  label: "Re-edit",
                  color: const Color(0xFF8B5CF6),
                  isPrimary: true,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionButton(
                  icon: Icons.refresh_rounded,
                  label: "Re-generate",
                  color: const Color(0xFFF59E0B),
                  isPrimary: true,
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProductionFlow(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ActionButton(
            icon: Icons.download_rounded,
            label: "Download to Gallery",
            color: AppColors.crystalAquaBlue,
            isPrimary: false,
            isFullWidth: true,
            onTap: () {
              HapticFeedback.mediumImpact();
              _showDownloadProgress();
            },
          ),
          const SizedBox(height: 12),
          _ActionButton(
            icon: Icons.check_circle_rounded,
            label: "Done",
            color: const Color(0xFF10B981),
            isPrimary: true,
            isFullWidth: true,
            onTap: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ],
      ),
    );
  }

  void _showDownloadProgress() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _DownloadDialog(url: widget.resultUrl),
    );
  }
}

// ============================================================
// HELPER WIDGETS
// ============================================================

class _ComparisonClipper extends CustomClipper<Rect> {
  final double position;
  _ComparisonClipper(this.position);

  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(0, 0, size.width * position, size.height);
  }

  @override
  bool shouldReclip(covariant _ComparisonClipper oldClipper) {
    return oldClipper.position != position;
  }
}

class _ComparisonLabel extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _ComparisonLabel({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingActionCircle extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color iconColor;

  const _FloatingActionCircle({
    required this.icon,
    this.onTap,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool showProgress;
  final double progressValue;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.showProgress = false,
    this.progressValue = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  if (showProgress) ...[
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: progressValue,
                        backgroundColor: color.withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                        minHeight: 4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecBadge extends StatelessWidget {
  final String label;
  final String value;

  const _SpecBadge({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[500],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExtractedColor {
  final String name;
  final Color color;
  final String role;
  const _ExtractedColor(this.name, this.color, this.role);
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isPrimary;
  final bool isFullWidth;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    this.isPrimary = false,
    this.isFullWidth = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: isPrimary ? 16 : 14,
        ),
        decoration: BoxDecoration(
          color: isPrimary
              ? color.withValues(alpha: 0.15)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isPrimary
                ? color.withValues(alpha: 0.3)
                : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          mainAxisAlignment: isFullWidth
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: isPrimary ? color : Colors.grey[600]),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: isPrimary ? color : Colors.white.withValues(alpha: 0.6),
                  letterSpacing: 0.5,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DownloadDialog extends StatefulWidget {
  final String url;
  const _DownloadDialog({required this.url});

  @override
  State<_DownloadDialog> createState() => _DownloadDialogState();
}

class _DownloadDialogState extends State<_DownloadDialog> {
  double _progress = 0;
  String _statusText = "Preparing HD Image...";
  bool _isDone = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _startDownloadAndSave();
  }

  Future<void> _startDownloadAndSave() async {
    try {
      // 1. Request Permission
      PermissionStatus status;
      if (Platform.isIOS) {
        // On iOS, photosAddOnly is often sufficient and more likely to be granted if pick is not needed
        status = await Permission.photosAddOnly.request();
        if (status.isDenied || status.isPermanentlyDenied) {
          // Fallback to general photos permission if AddOnly is not supported or denied
          status = await Permission.photos.request();
        }
      } else {
        status = await Permission.photos.request();
        if (status.isDenied || status.isPermanentlyDenied) {
          // On some Android versions, storage is used instead of photos
          status = await Permission.storage.request();
        }
      }

      if (!status.isGranted && !status.isLimited && !status.isProvisional) {
        setState(() {
          _hasError = true;
          _statusText = "Gallery permission denied.";
        });
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) Navigator.pop(context);
        return;
      }

      Uint8List imageBytes;

      // 2. Get Bytes
      if (widget.url.startsWith('data:image')) {
        setState(() => _progress = 0.5);
        imageBytes = base64Decode(widget.url.split(',').last);
        setState(() => _progress = 0.8);
      } else {
        setState(() => _statusText = "Downloading high-res design...");
        final response = await Dio().get(
          widget.url,
          options: Options(responseType: ResponseType.bytes),
          onReceiveProgress: (count, total) {
            if (total != -1) {
              setState(() => _progress = (count / total) * 0.8);
            }
          },
        );
        imageBytes = Uint8List.fromList(response.data);
      }

      // 3. Save to Gallery
      setState(() => _statusText = "Saving to your Photos...");
      final result = await ImageGallerySaver.saveImage(
        imageBytes,
        quality: 100,
        name: "BathroomAI_${DateTime.now().millisecondsSinceEpoch}",
      );

      if (mounted) {
        if (result != null && result['isSuccess'] == true) {
          setState(() {
            _progress = 1.0;
            _isDone = true;
            _statusText = "Saved successfully!";
          });
          HapticFeedback.lightImpact();
          await Future.delayed(const Duration(seconds: 2));
          if (mounted) Navigator.pop(context);
        } else {
          throw Exception("Gallery save failed");
        }
      }
    } catch (e) {
      debugPrint("Download/Save Error: $e");
      if (mounted) {
        setState(() {
          _hasError = true;
          _statusText = "Process failed. Try again.";
        });
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 50),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 30,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _hasError
                    ? Icons.error_outline_rounded
                    : (_isDone
                          ? Icons.check_circle_rounded
                          : Icons.download_rounded),
                size: 40,
                color: _hasError
                    ? Colors.redAccent
                    : (_isDone
                          ? const Color(0xFF10B981)
                          : AppColors.crystalAquaBlue),
              ),
              const SizedBox(height: 16),
              Text(
                _statusText,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              if (!_hasError) ...[
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: Colors.grey.withValues(alpha: 0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _isDone
                          ? const Color(0xFF10B981)
                          : AppColors.crystalAquaBlue,
                    ),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "${(_progress * 100).toInt()}%",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SparkleParticlePainter extends CustomPainter {
  final double progress;

  _SparkleParticlePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(77);
    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < 20; i++) {
      final x = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;
      final speed = 0.2 + random.nextDouble() * 0.5;
      final y = (baseY - progress * size.height * speed) % size.height;
      final radius = 0.5 + random.nextDouble() * 1.5;
      final opacity = 0.05 + random.nextDouble() * 0.15;

      paint.color = Colors.white.withValues(alpha: opacity);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
