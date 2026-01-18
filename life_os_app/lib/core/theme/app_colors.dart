import 'package:flutter/material.dart';

/// Life OS Color System
/// Dark-first design with beautiful light mode
class AppColors {
  AppColors._();

  // ============ BRAND COLORS ============
  static const Color primary = Color(0xFF6366F1);      // Indigo-500
  static const Color primaryLight = Color(0xFF818CF8); // Indigo-400
  static const Color primaryDark = Color(0xFF4F46E5);  // Indigo-600

  // Accent (customizable in premium)
  static const Color accent = Color(0xFF22D3EE);       // Cyan-400
  static const Color accentLight = Color(0xFF67E8F9); // Cyan-300
  static const Color accentDark = Color(0xFF06B6D4);  // Cyan-500

  // ============ SEMANTIC COLORS ============
  static const Color success = Color(0xFF10B981);      // Emerald-500
  static const Color successLight = Color(0xFF34D399); // Emerald-400
  static const Color warning = Color(0xFFF59E0B);      // Amber-500
  static const Color warningLight = Color(0xFFFBBF24); // Amber-400
  static const Color error = Color(0xFFEF4444);        // Red-500
  static const Color errorLight = Color(0xFFF87171);   // Red-400
  static const Color info = Color(0xFF3B82F6);         // Blue-500
  static const Color infoLight = Color(0xFF60A5FA);    // Blue-400

  // ============ DARK THEME ============
  static const Color darkBackground = Color(0xFF0F0F14);
  static const Color darkSurface = Color(0xFF16161D);
  static const Color darkSurfaceElevated = Color(0xFF1E1E28);
  static const Color darkSurfaceHighest = Color(0xFF26262F);
  static const Color darkBorder = Color(0xFF2D2D3A);
  static const Color darkBorderSubtle = Color(0xFF232330);

  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFA1A1AA);
  static const Color darkTextTertiary = Color(0xFF71717A);
  static const Color darkTextDisabled = Color(0xFF52525B);

  // ============ LIGHT THEME ============
  static const Color lightBackground = Color(0xFFFAFAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFF4F4F5);
  static const Color lightSurfaceHighest = Color(0xFFE4E4E7);
  static const Color lightBorder = Color(0xFFE4E4E7);
  static const Color lightBorderSubtle = Color(0xFFF4F4F5);

  static const Color lightTextPrimary = Color(0xFF18181B);
  static const Color lightTextSecondary = Color(0xFF52525B);
  static const Color lightTextTertiary = Color(0xFF71717A);
  static const Color lightTextDisabled = Color(0xFFA1A1AA);

  // ============ HABIT COLORS ============
  static const List<Color> habitColors = [
    Color(0xFF6366F1), // Indigo
    Color(0xFF8B5CF6), // Violet
    Color(0xFFEC4899), // Pink
    Color(0xFFEF4444), // Red
    Color(0xFFF97316), // Orange
    Color(0xFFFACC15), // Yellow
    Color(0xFF22C55E), // Green
    Color(0xFF14B8A6), // Teal
    Color(0xFF06B6D4), // Cyan
    Color(0xFF3B82F6), // Blue
  ];

  // ============ CHART COLORS ============
  static const List<Color> chartColors = [
    Color(0xFF6366F1),
    Color(0xFF22D3EE),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFFEC4899),
  ];

  // ============ GRADIENT COLORS ============
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFF8B5CF6)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent, Color(0xFF22D3EE)],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [success, Color(0xFF34D399)],
  );

  static const LinearGradient premiumGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFFD700),
      Color(0xFFFFA500),
      Color(0xFFFF8C00),
    ],
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1E1E28),
      Color(0xFF16161D),
    ],
  );

  // ============ MOOD COLORS ============
  static Color getMoodColor(int mood) {
    if (mood <= 2) return const Color(0xFFEF4444);
    if (mood <= 4) return const Color(0xFFF97316);
    if (mood <= 6) return const Color(0xFFFACC15);
    if (mood <= 8) return const Color(0xFF22C55E);
    return const Color(0xFF10B981);
  }

  // ============ STREAK COLORS ============
  static Color getStreakColor(int streak) {
    if (streak < 3) return const Color(0xFF71717A);
    if (streak < 7) return const Color(0xFF22C55E);
    if (streak < 14) return const Color(0xFF3B82F6);
    if (streak < 30) return const Color(0xFF8B5CF6);
    return const Color(0xFFFFD700);
  }

  // ============ HEATMAP COLORS ============
  static Color getHeatmapColor(double intensity, {bool isDark = true}) {
    if (intensity == 0) {
      return isDark ? darkSurfaceElevated : lightSurfaceElevated;
    }
    final baseColor = primary;
    return Color.lerp(
      isDark ? darkSurfaceElevated : lightSurfaceElevated,
      baseColor,
      intensity.clamp(0.0, 1.0),
    )!;
  }
}
