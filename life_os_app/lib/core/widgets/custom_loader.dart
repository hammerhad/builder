import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/theme.dart';

/// Custom premium loader - NO default CircularProgressIndicator
class CustomLoader extends StatelessWidget {
  final double size;
  final Color? color;
  final double strokeWidth;

  const CustomLoader({
    super.key,
    this.size = 48,
    this.color,
    this.strokeWidth = 3,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final loaderColor = color ?? AppColors.primary;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer ring
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: (isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceElevated),
                width: strokeWidth,
              ),
            ),
          ),
          // Animated arc
          SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter: _ArcPainter(
                color: loaderColor,
                strokeWidth: strokeWidth,
              ),
            ),
          )
              .animate(onPlay: (c) => c.repeat())
              .rotate(duration: 1200.ms, curve: Curves.easeInOut),
        ],
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  _ArcPainter({
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawArc(rect, -0.5, 2.0, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Pulsing dots loader
class DotsLoader extends StatelessWidget {
  final double dotSize;
  final Color? color;
  final double spacing;

  const DotsLoader({
    super.key,
    this.dotSize = 8,
    this.color,
    this.spacing = 8,
  });

  @override
  Widget build(BuildContext context) {
    final dotColor = color ?? AppColors.primary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing / 2),
          child: Container(
            width: dotSize,
            height: dotSize,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          )
              .animate(
                onPlay: (c) => c.repeat(),
                delay: (index * 150).ms,
              )
              .scaleXY(
                begin: 0.6,
                end: 1.0,
                duration: 400.ms,
                curve: Curves.easeInOut,
              )
              .then()
              .scaleXY(
                begin: 1.0,
                end: 0.6,
                duration: 400.ms,
                curve: Curves.easeInOut,
              ),
        );
      }),
    );
  }
}

/// Full screen loader overlay
class FullScreenLoader extends StatelessWidget {
  final String? message;

  const FullScreenLoader({
    super.key,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      color: (isDark ? AppColors.darkBackground : AppColors.lightBackground).withOpacity(0.9),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CustomLoader(size: 56),
            if (message != null) ...[
              AppSpacing.vGapLg,
              Text(
                message!,
                style: AppTypography.bodyMedium(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 200.ms);
  }
}

/// Skeleton loading widget
class SkeletonLoader extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final bool isCircle;

  const SkeletonLoader({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius,
    this.isCircle = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceElevated;
    final highlightColor = isDark ? AppColors.darkSurfaceHighest : AppColors.lightSurfaceHighest;

    return Container(
      width: isCircle ? height : width,
      height: height,
      decoration: BoxDecoration(
        color: baseColor,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : (borderRadius ?? AppSpacing.borderRadiusSm),
      ),
    )
        .animate(onPlay: (c) => c.repeat())
        .shimmer(
          duration: 1500.ms,
          color: highlightColor.withOpacity(0.3),
        );
  }
}

/// Card skeleton for list items
class CardSkeleton extends StatelessWidget {
  const CardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: AppSpacing.borderRadiusLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SkeletonLoader(height: 40, isCircle: true),
              AppSpacing.hGapMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLoader(
                      width: 120,
                      height: 16,
                      borderRadius: AppSpacing.borderRadiusSm,
                    ),
                    AppSpacing.vGapSm,
                    SkeletonLoader(
                      width: 80,
                      height: 12,
                      borderRadius: AppSpacing.borderRadiusSm,
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.vGapMd,
          SkeletonLoader(
            height: 12,
            borderRadius: AppSpacing.borderRadiusSm,
          ),
          AppSpacing.vGapSm,
          SkeletonLoader(
            width: 200,
            height: 12,
            borderRadius: AppSpacing.borderRadiusSm,
          ),
        ],
      ),
    );
  }
}

/// Habit grid skeleton
class HabitGridSkeleton extends StatelessWidget {
  final int rows;
  final int columns;

  const HabitGridSkeleton({
    super.key,
    this.rows = 5,
    this.columns = 7,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(rows, (rowIndex) {
        return Padding(
          padding: EdgeInsets.only(bottom: rowIndex < rows - 1 ? AppSpacing.sm : 0),
          child: Row(
            children: [
              SkeletonLoader(
                width: AppSpacing.habitNameWidth,
                height: AppSpacing.habitCellSize,
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              AppSpacing.hGapSm,
              ...List.generate(columns, (colIndex) {
                return Padding(
                  padding: EdgeInsets.only(right: colIndex < columns - 1 ? AppSpacing.habitCellSpacing : 0),
                  child: SkeletonLoader(
                    width: AppSpacing.habitCellSize,
                    height: AppSpacing.habitCellSize,
                    borderRadius: AppSpacing.borderRadiusSm,
                  ),
                );
              }),
            ],
          ),
        );
      }),
    );
  }
}
