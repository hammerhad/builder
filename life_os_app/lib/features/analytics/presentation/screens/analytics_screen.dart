import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/progress_ring.dart';
import '../../../../core/services/haptic_service.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  String _selectedPeriod = 'Week';
  final _periods = ['Week', 'Month', 'Year'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dark.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildPeriodSelector()),
            SliverToBoxAdapter(child: _buildOverviewCards()),
            SliverToBoxAdapter(child: _buildHabitCompletionChart()),
            SliverToBoxAdapter(child: _buildMoodTrendChart()),
            SliverToBoxAdapter(child: _buildCategoryBreakdown()),
            SliverToBoxAdapter(child: _buildStreakRankings()),
            SliverToBoxAdapter(child: _buildInsights()),
            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.chart.blue,
                  AppColors.chart.purple,
                ],
              ),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: const Icon(
              Iconsax.chart5,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Analytics',
                  style: AppTypography.headingMedium.copyWith(
                    color: AppColors.dark.textPrimary,
                  ),
                ),
                Text(
                  'Track your progress',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.dark.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              Iconsax.export,
              color: AppColors.dark.textSecondary,
            ),
            onPressed: () {},
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.1, end: 0);
  }

  Widget _buildPeriodSelector() {
    return Container(
      height: 44,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.dark.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: _periods.map((period) {
          final isSelected = period == _selectedPeriod;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedPeriod = period);
                HapticService.light();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.brand.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Center(
                  child: Text(
                    period,
                    style: AppTypography.labelMedium.copyWith(
                      color: isSelected
                          ? Colors.white
                          : AppColors.dark.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildOverviewCards() {
    return Container(
      height: 140,
      margin: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: _OverviewCard(
              title: 'Completion Rate',
              value: '87%',
              change: '+5%',
              isPositive: true,
              icon: Iconsax.tick_circle,
              color: AppColors.chart.green,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: _OverviewCard(
              title: 'Avg Mood',
              value: '3.8',
              change: '+0.3',
              isPositive: true,
              icon: Iconsax.emoji_happy,
              color: AppColors.chart.yellow,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: _OverviewCard(
              title: 'Active Streak',
              value: '12',
              change: 'days',
              isPositive: true,
              icon: Iconsax.flash,
              color: AppColors.chart.orange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitCompletionChart() {
    return AppCard(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Habit Completion',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.dark.textPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.semantic.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Iconsax.arrow_up_3,
                        color: AppColors.semantic.success,
                        size: 12,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '12% vs last week',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.semantic.success,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 100,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => AppColors.dark.surfaceLight,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          '${rod.toY.toInt()}%',
                          AppTypography.labelSmall.copyWith(
                            color: AppColors.dark.textPrimary,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                          return Text(
                            days[value.toInt()],
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.dark.textTertiary,
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          if (value % 25 != 0) return const SizedBox.shrink();
                          return Text(
                            '${value.toInt()}%',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.dark.textTertiary,
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 25,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: AppColors.dark.border,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    _makeBarGroup(0, 85),
                    _makeBarGroup(1, 92),
                    _makeBarGroup(2, 78),
                    _makeBarGroup(3, 100),
                    _makeBarGroup(4, 88),
                    _makeBarGroup(5, 75),
                    _makeBarGroup(6, 90),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.05, end: 0);
  }

  BarChartGroupData _makeBarGroup(int x, double y) {
    final isToday = x == DateTime.now().weekday - 1;
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          width: 28,
          borderRadius: BorderRadius.circular(6),
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: isToday
                ? [AppColors.brand.primary, AppColors.brand.secondary]
                : [
                    AppColors.chart.blue.withOpacity(0.8),
                    AppColors.chart.blue.withOpacity(0.4),
                  ],
          ),
        ),
      ],
    );
  }

  Widget _buildMoodTrendChart() {
    return AppCard(
      margin: const EdgeInsets.all(AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mood Trend',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.dark.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 180,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 1,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: AppColors.dark.border,
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final emojis = ['', '😔', '😕', '😐', '😊', '😄'];
                          if (value < 1 || value > 5) return const SizedBox.shrink();
                          return Text(
                            emojis[value.toInt()],
                            style: const TextStyle(fontSize: 12),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                          return Text(
                            days[value.toInt()],
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.dark.textTertiary,
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: const [
                        FlSpot(0, 4),
                        FlSpot(1, 3),
                        FlSpot(2, 4),
                        FlSpot(3, 5),
                        FlSpot(4, 4),
                        FlSpot(5, 3),
                        FlSpot(6, 4),
                      ],
                      isCurved: true,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.chart.purple,
                          AppColors.chart.blue,
                        ],
                      ),
                      barWidth: 3,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, bar, index) =>
                            FlDotCirclePainter(
                          radius: 5,
                          color: AppColors.getMoodColor(spot.y.toInt()),
                          strokeWidth: 2,
                          strokeColor: AppColors.dark.background,
                        ),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.chart.purple.withOpacity(0.2),
                            AppColors.chart.purple.withOpacity(0.0),
                          ],
                        ),
                      ),
                    ),
                  ],
                  minY: 1,
                  maxY: 5,
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.05, end: 0);
  }

  Widget _buildCategoryBreakdown() {
    return AppCard(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Time by Category',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.dark.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                SizedBox(
                  width: 140,
                  height: 140,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 35,
                      sections: [
                        PieChartSectionData(
                          value: 40,
                          color: AppColors.chart.blue,
                          radius: 25,
                          showTitle: false,
                        ),
                        PieChartSectionData(
                          value: 25,
                          color: AppColors.chart.purple,
                          radius: 25,
                          showTitle: false,
                        ),
                        PieChartSectionData(
                          value: 20,
                          color: AppColors.chart.green,
                          radius: 25,
                          showTitle: false,
                        ),
                        PieChartSectionData(
                          value: 15,
                          color: AppColors.chart.orange,
                          radius: 25,
                          showTitle: false,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    children: [
                      _CategoryLegend(
                        color: AppColors.chart.blue,
                        label: 'Health & Fitness',
                        percentage: 40,
                      ),
                      _CategoryLegend(
                        color: AppColors.chart.purple,
                        label: 'Personal Growth',
                        percentage: 25,
                      ),
                      _CategoryLegend(
                        color: AppColors.chart.green,
                        label: 'Productivity',
                        percentage: 20,
                      ),
                      _CategoryLegend(
                        color: AppColors.chart.orange,
                        label: 'Relationships',
                        percentage: 15,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.05, end: 0);
  }

  Widget _buildStreakRankings() {
    return AppCard(
      margin: const EdgeInsets.all(AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Top Streaks',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.dark.textPrimary,
                  ),
                ),
                Icon(
                  Iconsax.flash_15,
                  color: AppColors.chart.orange,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _StreakItem(
              rank: 1,
              habit: 'Morning Meditation',
              streak: 45,
              color: AppColors.habit.indigo,
            ),
            _StreakItem(
              rank: 2,
              habit: 'Read 30 mins',
              streak: 32,
              color: AppColors.habit.emerald,
            ),
            _StreakItem(
              rank: 3,
              habit: 'Exercise',
              streak: 21,
              color: AppColors.habit.rose,
            ),
            _StreakItem(
              rank: 4,
              habit: 'Drink 8 glasses',
              streak: 18,
              color: AppColors.habit.cyan,
            ),
          ],
        ),
      ),
    ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.05, end: 0);
  }

  Widget _buildInsights() {
    return AppCard(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      gradient: LinearGradient(
        colors: [
          AppColors.brand.primary.withOpacity(0.1),
          AppColors.brand.secondary.withOpacity(0.1),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.brand.primary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Icon(
                    Iconsax.magic_star,
                    color: AppColors.brand.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'AI Insights',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.dark.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _InsightItem(
              icon: Iconsax.trend_up,
              text: 'Your mood is 23% higher on days when you exercise',
              color: AppColors.semantic.success,
            ),
            _InsightItem(
              icon: Iconsax.moon,
              text: 'Getting 7+ hours of sleep improves your habit completion by 35%',
              color: AppColors.chart.purple,
            ),
            _InsightItem(
              icon: Iconsax.timer,
              text: 'You\'re most productive between 9-11 AM',
              color: AppColors.chart.blue,
            ),
          ],
        ),
      ),
    ).animate(delay: 500.ms).fadeIn().slideY(begin: 0.05, end: 0);
  }
}

class _OverviewCard extends StatelessWidget {
  final String title;
  final String value;
  final String change;
  final bool isPositive;
  final IconData icon;
  final Color color;

  const _OverviewCard({
    required this.title,
    required this.value,
    required this.change,
    required this.isPositive,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: AppTypography.headingMedium.copyWith(
                    color: AppColors.dark.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    if (change.startsWith('+') || change.startsWith('-'))
                      Icon(
                        isPositive ? Iconsax.arrow_up_3 : Iconsax.arrow_down,
                        color: isPositive
                            ? AppColors.semantic.success
                            : AppColors.semantic.error,
                        size: 12,
                      ),
                    const SizedBox(width: 2),
                    Text(
                      change,
                      style: AppTypography.labelSmall.copyWith(
                        color: change.startsWith('+') || change.startsWith('-')
                            ? (isPositive
                                ? AppColors.semantic.success
                                : AppColors.semantic.error)
                            : AppColors.dark.textTertiary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Text(
              title,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.dark.textTertiary,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    ).animate(delay: 50.ms).fadeIn().scale(begin: const Offset(0.95, 0.95));
  }
}

class _CategoryLegend extends StatelessWidget {
  final Color color;
  final String label;
  final int percentage;

  const _CategoryLegend({
    required this.color,
    required this.label,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.dark.textSecondary,
              ),
            ),
          ),
          Text(
            '$percentage%',
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.dark.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakItem extends StatelessWidget {
  final int rank;
  final String habit;
  final int streak;
  final Color color;

  const _StreakItem({
    required this.rank,
    required this.habit,
    required this.streak,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.dark.background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: rank == 1
                  ? AppColors.chart.yellow.withOpacity(0.2)
                  : AppColors.dark.surfaceLight,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$rank',
                style: AppTypography.labelSmall.copyWith(
                  color: rank == 1
                      ? AppColors.chart.yellow
                      : AppColors.dark.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              habit,
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.dark.textPrimary,
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Iconsax.flash_15,
                color: AppColors.chart.orange,
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                '$streak',
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.chart.orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InsightItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _InsightItem({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.dark.textSecondary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
