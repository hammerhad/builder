import 'package:flutter/services.dart';

/// Haptic feedback service for premium feel
class HapticService {
  HapticService._();

  /// Light impact - for toggles, selections
  static void light() {
    HapticFeedback.lightImpact();
  }

  /// Medium impact - for completions, confirmations
  static void medium() {
    HapticFeedback.mediumImpact();
  }

  /// Heavy impact - for important actions, errors
  static void heavy() {
    HapticFeedback.heavyImpact();
  }

  /// Selection click - for scrolling through options
  static void selection() {
    HapticFeedback.selectionClick();
  }

  /// Vibrate - for notifications, alerts
  static void vibrate() {
    HapticFeedback.vibrate();
  }

  /// Success feedback
  static void success() {
    HapticFeedback.mediumImpact();
  }

  /// Error feedback
  static void error() {
    HapticFeedback.heavyImpact();
  }

  /// Toggle feedback
  static void toggle() {
    HapticFeedback.lightImpact();
  }

  /// Button tap feedback
  static void tap() {
    HapticFeedback.lightImpact();
  }

  /// Long press feedback
  static void longPress() {
    HapticFeedback.mediumImpact();
  }

  /// Drag start feedback
  static void dragStart() {
    HapticFeedback.lightImpact();
  }

  /// Drag end feedback
  static void dragEnd() {
    HapticFeedback.mediumImpact();
  }

  /// Celebration feedback (multiple haptics)
  static Future<void> celebration() async {
    HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    HapticFeedback.mediumImpact();
  }
}
