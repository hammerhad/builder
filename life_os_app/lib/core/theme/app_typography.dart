import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Life OS Typography System
/// Clean, modern, Gen-Z friendly
class AppTypography {
  AppTypography._();

  // ============ FONT FAMILIES ============
  static String get _fontFamily => 'Inter';

  static TextStyle _baseStyle({
    required double fontSize,
    required FontWeight fontWeight,
    required double letterSpacing,
    required double height,
    Color? color,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      height: height,
      color: color,
    );
  }

  // ============ DISPLAY ============
  static TextStyle displayLarge({Color? color}) => _baseStyle(
        fontSize: 56,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.5,
        height: 1.1,
        color: color,
      );

  static TextStyle displayMedium({Color? color}) => _baseStyle(
        fontSize: 44,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.0,
        height: 1.15,
        color: color,
      );

  static TextStyle displaySmall({Color? color}) => _baseStyle(
        fontSize: 36,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.5,
        height: 1.2,
        color: color,
      );

  // ============ HEADINGS ============
  static TextStyle h1({Color? color}) => _baseStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.25,
        color: color,
      );

  static TextStyle h2({Color? color}) => _baseStyle(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        height: 1.3,
        color: color,
      );

  static TextStyle h3({Color? color}) => _baseStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.35,
        color: color,
      );

  static TextStyle h4({Color? color}) => _baseStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        height: 1.4,
        color: color,
      );

  static TextStyle h5({Color? color}) => _baseStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.4,
        color: color,
      );

  static TextStyle h6({Color? color}) => _baseStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.5,
        color: color,
      );

  // ============ BODY ============
  static TextStyle bodyLarge({Color? color}) => _baseStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.15,
        height: 1.5,
        color: color,
      );

  static TextStyle bodyMedium({Color? color}) => _baseStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.15,
        height: 1.5,
        color: color,
      );

  static TextStyle bodySmall({Color? color}) => _baseStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.2,
        height: 1.5,
        color: color,
      );

  // ============ LABELS ============
  static TextStyle labelLarge({Color? color}) => _baseStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        height: 1.4,
        color: color,
      );

  static TextStyle labelMedium({Color? color}) => _baseStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        height: 1.4,
        color: color,
      );

  static TextStyle labelSmall({Color? color}) => _baseStyle(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
        height: 1.4,
        color: color,
      );

  // ============ BUTTON ============
  static TextStyle buttonLarge({Color? color}) => _baseStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        height: 1.25,
        color: color,
      );

  static TextStyle buttonMedium({Color? color}) => _baseStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        height: 1.3,
        color: color,
      );

  static TextStyle buttonSmall({Color? color}) => _baseStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        height: 1.35,
        color: color,
      );

  // ============ CAPTION ============
  static TextStyle caption({Color? color}) => _baseStyle(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.3,
        height: 1.4,
        color: color,
      );

  static TextStyle captionBold({Color? color}) => _baseStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        height: 1.4,
        color: color,
      );

  // ============ SPECIAL ============
  static TextStyle mono({Color? color}) => GoogleFonts.jetBrainsMono(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.5,
        color: color,
      );

  static TextStyle number({Color? color}) => _baseStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.0,
        color: color,
      );

  static TextStyle numberSmall({Color? color}) => _baseStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.0,
        color: color,
      );

  static TextStyle streak({Color? color}) => _baseStyle(
        fontSize: 48,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.0,
        height: 1.0,
        color: color,
      );
}
