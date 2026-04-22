import 'package:flutter/material.dart';

class AppColors {
  // ═══════ BATHROOM AI — Cyber-Arctic Luxe Palette ═══════
  // A hyper-modern, high-contrast dark theme with glowing accents.

  // Core Accents
  static const Color primary = Color(0xFF00FFD1);      // Electric Aurora Teal
  static const Color accent = Color(0xFF6366F1);       // Cyber Indigo
  static const Color gold = Color(0xFFFFD700);         // Luxury Gold for premium elements

  // Dark Neutrals
  static const Color background = Color(0xFF040608);   // Pure Obsidian
  static const Color backgroundDark = Color(0xFF040608);
  static const Color backgroundLight = Color(0xFF040608); // Keeping dark for this total redesign
  
  static const Color surface = Color(0xFF0D1216);      // Deep Slate Surface
  static const Color surfaceGlass = Color(0x1AFFFFFF); // Frosted Glass Effect

  // Text Selection
  static const Color textMain = Color(0xFFFFFFFF);     // Ultra White
  static const Color textSecondary = Color(0xFF94A3B8); // Muted Blue-Grey
  static const Color textMuted = Color(0xFF475569);    // Slate 600

  // Semantic Aliases
  static const Color crystalAquaBlue = primary;
  static const Color sunlightGold = gold;
  static const Color sandGlow = accent;
  static const Color textDark = Color(0xFF0A0A0A);
  static const Color textLight = Colors.white;

  // Gradients
  static const LinearGradient auroraGradient = LinearGradient(
    colors: [Color(0xFF00FFD1), Color(0xFF6366F1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient obsidianGradient = LinearGradient(
    colors: [Color(0xFF0A0F14), Color(0xFF040608)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient glassGradient = LinearGradient(
    colors: [Color(0x33FFFFFF), Color(0x0AFFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient premiumGradient = LinearGradient(
    colors: [Color(0xFF00FFD1), Color(0xFF6366F1), Color(0xFFD946EF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
}
