import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/theme.dart';

/// Custom animated progress ring
class ProgressRing extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final double size;
  final double strokeWidth;
  final Color? progressColor;
  final Color? trackColor;
  final Widget? center;
  final bool animate;
  final Duration animationDuration;
  final bool showPercentage;
  final LinearGradient? gradient;

  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 80,
    this.strokeWidth = 8,
    this.progressColor,
    this.trackColor,
    this.center,
    this.animate = true,
    this.animationDuration = const Duration(milliseconds: 800),
    this.showPercentage = false,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final track = trackColor ??
        (isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceElevated);
    final progressClr = progressColor ?? AppColors.primary;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (animate)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0)),
              duration: animationDuration,
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return CustomPaint(
                  size: Size(size, size),
                  painter: _ProgressRingPainter(
                    progress: value,
                    strokeWidth: strokeWidth,
                    trackColor: track,
                    progressColor: progressClr,
                    gradient: gradient,
                  ),
                );
              },
            )
          else
            CustomPaint(
              size: Size(size, size),
              painter: _ProgressRingPainter(
                progress: progress.clamp(0.0, 1.0),
                strokeWidth: strokeWidth,
                trackColor: track,
                progressColor: progressClr,
                gradient: gradient,
              ),
            ),
          if (center != null)
            center!
          else if (showPercentage)
            Text(
              '${(progress * 100).toInt()}%',
              style: AppTypography.numberSmall(
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
        ],
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color trackColor;
  final Color progressColor;
  final LinearGradient? gradient;

  _ProgressRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
    required this.progressColor,
    this.gradient,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Draw track
    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    // Draw progress
    final progressPaint = Paint()
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (gradient != null) {
      progressPaint.shader = gradient!.createShader(rect);
    } else {
      progressPaint.color = progressColor;
    }

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      rect,
      -math.pi / 2, // Start from top
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor;
  }
}

/// Multiple rings stacked (like Apple Fitness)
class MultiProgressRing extends StatelessWidget {
  final List<RingData> rings;
  final double size;
  final double strokeWidth;
  final double gap;
  final Widget? center;

  const MultiProgressRing({
    super.key,
    required this.rings,
    this.size = 120,
    this.strokeWidth = 10,
    this.gap = 4,
    this.center,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceElevated;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ...rings.asMap().entries.map((entry) {
            final index = entry.key;
            final ring = entry.value;
            final ringSize = size - (index * (strokeWidth + gap) * 2);

            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: ring.progress.clamp(0.0, 1.0)),
              duration: Duration(milliseconds: 800 + (index * 150)),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return CustomPaint(
                  size: Size(ringSize, ringSize),
                  painter: _ProgressRingPainter(
                    progress: value,
                    strokeWidth: strokeWidth,
                    trackColor: trackColor,
                    progressColor: ring.color,
                  ),
                );
              },
            );
          }),
          if (center != null) center!,
        ],
      ),
    );
  }
}

class RingData {
  final double progress;
  final Color color;
  final String? label;

  const RingData({
    required this.progress,
    required this.color,
    this.label,
  });
}

/// Small inline progress ring
class MiniProgressRing extends StatelessWidget {
  final double progress;
  final double size;
  final Color? color;

  const MiniProgressRing({
    super.key,
    required this.progress,
    this.size = 24,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ProgressRing(
      progress: progress,
      size: size,
      strokeWidth: 3,
      progressColor: color,
      animate: true,
      animationDuration: const Duration(milliseconds: 500),
    );
  }
}

/// Weekly rings row (7 days)
class WeeklyProgressRings extends StatelessWidget {
  final List<double> dailyProgress; // 7 values (0.0 to 1.0)
  final List<String>? labels;
  final double ringSize;
  final int highlightIndex;

  const WeeklyProgressRings({
    super.key,
    required this.dailyProgress,
    this.labels,
    this.ringSize = 40,
    this.highlightIndex = -1,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        final progress = index < dailyProgress.length ? dailyProgress[index] : 0.0;
        final label = labels != null && index < labels!.length
            ? labels![index]
            : defaultLabels[index];
        final isHighlighted = index == highlightIndex;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                if (isHighlighted)
                  Container(
                    width: ringSize + 8,
                    height: ringSize + 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withOpacity(0.1),
                    ),
                  ),
                ProgressRing(
                  progress: progress,
                  size: ringSize,
                  strokeWidth: 4,
                  showPercentage: false,
                  center: Text(
                    '${(progress * 100).toInt()}',
                    style: AppTypography.labelSmall(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                ),
              ],
            ),
            AppSpacing.vGapXs,
            Text(
              label,
              style: AppTypography.caption(
                color: isHighlighted
                    ? AppColors.primary
                    : (isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.lightTextTertiary),
              ),
            ),
          ],
        )
            .animate(delay: (index * 50).ms)
            .fadeIn(duration: 300.ms)
            .scale(
              begin: const Offset(0.8, 0.8),
              end: const Offset(1, 1),
              duration: 300.ms,
            );
      }),
    );
  }
}
