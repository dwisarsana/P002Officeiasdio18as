import 'dart:io';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:bathroom_ai/core/constants/app_colors.dart';
import 'package:bathroom_ai/core/storage/storage_service.dart';
import 'package:bathroom_ai/features/result/result_screen.dart';
import 'package:bathroom_ai/mock/mock_bathroom_styles.dart';
import 'package:bathroom_ai/mock/mock_decor_types.dart';
import 'package:bathroom_ai/src/constant.dart';
import 'package:bathroom_ai/widgets/atmospheric_background.dart';

// Import Stages
import 'widgets/stage1_import.dart';
import 'widgets/stage2_structure.dart';
import 'widgets/stage3_customization.dart';
import 'widgets/stage4_transformation.dart';
import 'package:bathroom_ai/core/storage/file_persistence_service.dart';

class ProductionFlow extends StatefulWidget {
  const ProductionFlow({super.key});

  @override
  State<ProductionFlow> createState() => _ProductionFlowState();
}

class _ProductionFlowState extends State<ProductionFlow> with TickerProviderStateMixin {
  int _currentStage = 0;

  // Selection State
  BathroomStyle? _selectedStyle;
  String _generatedPrompt = '';
  File? _originalImage;

  void _nextStage() {
    HapticFeedback.mediumImpact();
    setState(() {
      _currentStage++;
    });
  }

  void _prevStage() {
    HapticFeedback.lightImpact();
    setState(() {
      if (_currentStage > 0) _currentStage--;
    });
  }

  final List<_StageInfo> _stages = [
    const _StageInfo(Icons.camera_alt_rounded, "Import"),
    const _StageInfo(Icons.architecture_rounded, "Style"),
    const _StageInfo(Icons.tune_rounded, "Studio"),
    const _StageInfo(Icons.auto_awesome_rounded, "Synthesize"),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: AtmosphericBackground()),
          
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(context),
                if (_currentStage < 3) _buildProgressIndicator(),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 600),
                    switchInCurve: Curves.easeInOutCubic,
                    switchOutCurve: Curves.easeInOutCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.05, 0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: _buildStageContent(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildGlassButton(
            _currentStage == 0 ? Icons.close_rounded : Icons.arrow_back_ios_new_rounded,
            () {
              if (_currentStage > 0) _prevStage();
              else Navigator.pop(context);
            },
          ),
          
          if (_currentStage < 3)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppColors.auroraGradient,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.black.withValues(alpha: 0.1)),
              ),
              child: Row(
                children: [
                  Icon(_stages[_currentStage].icon, size: 14, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    _stages[_currentStage].label.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),

          _buildGlassButton(Icons.help_outline_rounded, () => _showHelpSheet(context)),
        ],
      ),
    );
  }

  Widget _buildGlassButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.black.withValues(alpha: 0.1)),
            ),
            child: Icon(icon, color: AppColors.textMain, size: 18),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: List.generate(4, (index) {
          final isActive = index <= _currentStage;
          final isCurrent = index == _currentStage;
          
          return Expanded(
            child: Row(
              children: [
                AnimatedContainer(
                  duration: 400.ms,
                  width: isCurrent ? 12 : 8,
                  height: isCurrent ? 12 : 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive ? AppColors.primary : AppColors.textMuted.withValues(alpha: 0.1),
                    boxShadow: isCurrent ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.5),
                        blurRadius: 10,
                      )
                    ] : [],
                  ),
                ),
                if (index < 3)
                  Expanded(
                    child: AnimatedContainer(
                      duration: 400.ms,
                      height: 2,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            AppColors.primary.withValues(alpha: 0.8),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  void _showHelpSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.grey[900]?.withValues(alpha: 0.95),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            const Text("Production Studio", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 32),
            ...List.generate(4, (i) => Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                children: [
                  Icon(_stages[i].icon, color: AppColors.crystalAquaBlue, size: 24),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_stages[i].label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(_getHelpText(i), style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  String _getHelpText(int index) {
    switch (index) {
      case 0: return "Import a clean photo of your space.";
      case 1: return "Select a base aesthetic conceptual style.";
      case 2: return "Fine-tune and customize each detail.";
      case 3: return "AI synthesizes your unique masterpiece.";
      default: return "";
    }
  }

  Widget _buildStageContent() {
    switch (_currentStage) {
      case 0:
        return Stage1Import(
          key: const ValueKey(0),
          onNext: _nextStage,
          onImagePicked: (file) async {
            final persistedFile = await FilePersistenceService().persistImage(file);
            setState(() => _originalImage = persistedFile);
          },
        );
      case 1:
        return Stage2Structure(
          key: const ValueKey(1),
          onSelect: (style) {
            setState(() => _selectedStyle = style);
            StorageService().setString(StorageService.keySelectedBathroomStyle, style.id);
            _nextStage();
          },
        );
      case 2:
        return Stage3Customization(
          key: const ValueKey(2),
          waterTypes: mockDecorTypes,
          selectedStyle: _selectedStyle,
          originalImage: _originalImage,
          onGenerate: (decor, tile, lighting, light, prompt) async {
            final allowed = await PremiumGate.checkGate(context);
            if (!allowed) return;

            setState(() => _generatedPrompt = prompt);
            StorageService().setString(StorageService.keySelectedDecorType, decor.id);
            StorageService().setString(StorageService.keySelectedFlooringMaterial, tile);
            StorageService().setString(StorageService.keyLightingMode, lighting);
            StorageService().setDouble(StorageService.keyNaturalLight, light);
            _nextStage();
          },
        );
      case 3:
        return Stage4Transformation(
          key: const ValueKey(3),
          originalImage: _originalImage!,
          prompt: _generatedPrompt,
          onComplete: (resultUrl) {
            Navigator.pushReplacement(
              context,
              PageRouteBuilder(
                pageBuilder: (_, __, ___) => ResultScreen(
                  originalImage: _originalImage,
                  resultUrl: resultUrl ?? '',
                  prompt: _generatedPrompt,
                ),
                transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
                transitionDuration: const Duration(milliseconds: 1000),
              ),
            );
          },
        );
      default: return Container();
    }
  }
}

class _StageInfo {
  final IconData icon;
  final String label;
  const _StageInfo(this.icon, this.label);
}
