import 'package:flutter/material.dart';

/// App Color Palette - Production-Ready Design System
class AppColors {
  // Primary Gradient Colors (Teal to Cyan)
  static const Color primary = Color(0xFF14B8A6); // Teal-500
  static const Color primaryLight = Color(0xFF2DD4BF); // Teal-400
  static const Color primaryDark = Color(0xFF0F766E); // Teal-700
  
  // Secondary Gradient Colors (Blue)
  static const Color secondary = Color(0xFF3B82F6); // Blue-500
  static const Color secondaryLight = Color(0xFF60A5FA); // Blue-400
  static const Color secondaryDark = Color(0xFF1E40AF); // Blue-800
  
  // Accent Colors (Amber/Orange for highlights)
  static const Color accent = Color(0xFFF59E0B); // Amber-500
  static const Color accentLight = Color(0xFFFBBF24); // Amber-400
  static const Color accentDark = Color(0xFFD97706); // Amber-600
  
  // Semantic Colors
  static const Color success = Color(0xFF10B981); // Green-500
  static const Color successLight = Color(0xFF34D399); // Green-400
  static const Color error = Color(0xFFEF4444); // Red-500
  static const Color errorLight = Color(0xFFF87171); // Red-400
  static const Color warning = Color(0xFFF59E0B); // Amber-500
  static const Color info = Color(0xFF3B82F6); // Blue-500
  
  // Neutral Colors
  static const Color background = Color(0xFFF9FAFB); // Gray-50
  static const Color backgroundDark = Color(0xFF111827); // Gray-900
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1F2937); // Gray-800
  
  // Text Colors
  static const Color textPrimary = Color(0xFF111827); // Gray-900
  static const Color textSecondary = Color(0xFF6B7280); // Gray-500
  static const Color textTertiary = Color(0xFF9CA3AF); // Gray-400
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  
  // Glass Effect Colors (with opacity)
  static const Color glassBackground = Color(0x40FFFFFF); // 25% white
  static const Color glassBorder = Color(0x33FFFFFF); // 20% white
  static const Color glassBackgroundDark = Color(0x1AFFFFFF); // 10% white
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondary, secondaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient accentGradient = LinearGradient(
    colors: [accent, accentLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient heroGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient shimmerGradient = LinearGradient(
    colors: [
      Color(0xFFE5E7EB), // Gray-200
      Color(0xFFF3F4F6), // Gray-100
      Color(0xFFE5E7EB), // Gray-200
    ],
    begin: Alignment(-1.0, -0.3),
    end: Alignment(1.0, 0.3),
  );
}
