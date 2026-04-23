import 'package:flutter/material.dart';

class AppColors {
  // ═══════ OFFICE AI — Sleek Corporate Dark Palette ═══════
  // A professional, high-contrast dark theme for corporate environments.

  // Core Accents
  static const Color primary = Color(0xFF3B82F6);      // Corporate Blue
  static const Color accent = Color(0xFF10B981);       // Emerald Green
  static const Color gold = Color(0xFFF59E0B);         // Premium Amber

  // Dark Neutrals
  static const Color background = Color(0xFF0F172A);   // Deep Slate Background
  static const Color backgroundDark = Color(0xFF020617);
  static const Color backgroundLight = Color(0xFF1E293B);
  
  static const Color surface = Color(0xFF1E293B);      // Slate Surface
  static const Color surfaceGlass = Color(0x1AFFFFFF); // Frosted Glass Effect

  // Text Selection
  static const Color textMain = Color(0xFFF8FAFC);     // Pure White/Slate 50
  static const Color textSecondary = Color(0xFF94A3B8); // Muted Slate 400
  static const Color textMuted = Color(0xFF64748B);    // Slate 500

  // Semantic Aliases
  static const Color crystalAquaBlue = primary; // Keeping alias to avoid breaking code
  static const Color sunlightGold = gold;
  static const Color sandGlow = accent;
  static const Color textDark = Color(0xFF020617);
  static const Color textLight = Colors.white;

  // Gradients
  static const LinearGradient auroraGradient = LinearGradient(
    colors: [Color(0xFF3B82F6), Color(0xFF10B981)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient obsidianGradient = LinearGradient(
    colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient glassGradient = LinearGradient(
    colors: [Color(0x22FFFFFF), Color(0x05FFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient premiumGradient = LinearGradient(
    colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6), Color(0xFFEC4899)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
}
