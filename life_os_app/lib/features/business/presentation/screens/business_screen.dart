import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/progress_ring.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../shared/domain/models/business_model.dart';

// Sample data providers
final weeklyKPIsProvider = StateProvider<List<WeeklyKPI>>((ref) => [
  WeeklyKPI(
    id: '1',
    weekNumber: 3,
    year: 2025,
    revenue: 12500,
    revenueTarget: 15000,
    calls: 28,
    callsTarget: 30,
    meetings: 8,
    meetingsTarget: 10,
    proposals: 5,
    proposalsTarget: 5,
    deals: 2,
    dealsTarget: 3,
    notes: 'Good progress on enterprise accounts',
  ),
]);

final leadsProvider = StateProvider<List<Lead>>((ref) => [
  Lead(
    id: '1',
    name: 'TechCorp Inc',
    contactName: 'Sarah Johnson',
    email: 'sarah@techcorp.com',
    stage: LeadStage.proposal,
    value: 25000,
    probability: 0.7,
    nextFollowUp: DateTime.now().add(const Duration(days: 2)),
    notes: 'Sent proposal, waiting for feedback',
  ),
  Lead(
    id: '2',
    name: 'StartupXYZ',
    contactName: 'Mike Chen',
    email: 'mike@startupxyz.com',
    stage: LeadStage.meeting,
    value: 8000,
    probability: 0.5,
    nextFollowUp: DateTime.now().add(const Duration(days: 1)),
  ),
  Lead(
    id: '3',
    name: 'Enterprise Solutions',
    contactName: 'Lisa Park',
    email: 'lisa@enterprise.com',
    stage: LeadStage.cold,
    value: 50000,
    probability: 0.2,
  ),
  Lead(
    id: '4',
    name: 'Digital Agency Pro',
    contactName: 'James Wilson',
    email: 'james@dagency.com',
    stage: LeadStage.negotiation,
    value: 15000,
    probability: 0.85,
    nextFollowUp: DateTime.now(),
  ),
]);

class BusinessScreen extends ConsumerStatefulWidget {
  const BusinessScreen({super.key});

  @override
  ConsumerState<BusinessScreen> createState() => _BusinessScreenState();
}

class _BusinessScreenState extends ConsumerState<BusinessScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dark.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildKPIView(),
                  _buildPipelineView(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddOptions,
        backgroundColor: AppColors.brand.primary,
        child: const Icon(Iconsax.add, color: Colors.white),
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
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: const Icon(
              Iconsax.briefcase5,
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
                  'Business',
                  style: AppTypography.headingMedium.copyWith(
                    color: AppColors.dark.textPrimary,
                  ),
                ),
                Text(
                  'Week 3, January 2025',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.dark.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              Iconsax.setting_2,
              color: AppColors.dark.textSecondary,
            ),
            onPressed: () {},
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.1, end: 0);
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.dark.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppColors.brand.primary,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.dark.textSecondary,
        labelStyle: AppTypography.labelMedium,
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(text: 'KPIs'),
          Tab(text: 'Pipeline'),
        ],
      ),
    );
  }

  Widget _buildKPIView() {
    final kpis = ref.watch(weeklyKPIsProvider);
    final currentKPI = kpis.isNotEmpty ? kpis.first : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          if (currentKPI != null) ...[
            _buildWeeklyOverview(currentKPI),
            const SizedBox(height: AppSpacing.md),
            _buildKPIGrid(currentKPI),
            const SizedBox(height: AppSpacing.md),
            _buildRevenueChart(),
          ],
        ],
      ),
    );
  }

  Widget _buildWeeklyOverview(WeeklyKPI kpi) {
    final revenueProgress = kpi.revenueTarget > 0
        ? (kpi.revenue / kpi.revenueTarget).clamp(0.0, 1.0)
        : 0.0;

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Weekly Revenue',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.dark.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '\$${_formatNumber(kpi.revenue)}',
                            style: AppTypography.displayMedium.copyWith(
                              color: AppColors.dark.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            '/ \$${_formatNumber(kpi.revenueTarget)}',
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.dark.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                ProgressRing(
                  progress: revenueProgress,
                  size: 80,
                  strokeWidth: 8,
                  progressColor: AppColors.brand.primary,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${(revenueProgress * 100).toInt()}%',
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.dark.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              child: LinearProgressIndicator(
                value: revenueProgress,
                backgroundColor: AppColors.dark.surfaceLight,
                valueColor: AlwaysStoppedAnimation(
                  revenueProgress >= 1.0
                      ? AppColors.semantic.success
                      : AppColors.brand.primary,
                ),
                minHeight: 8,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.05, end: 0);
  }

  Widget _buildKPIGrid(WeeklyKPI kpi) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: AppSpacing.md,
      crossAxisSpacing: AppSpacing.md,
      childAspectRatio: 1.3,
      children: [
        _KPICard(
          title: 'Calls',
          current: kpi.calls,
          target: kpi.callsTarget,
          icon: Iconsax.call,
          color: AppColors.chart.blue,
        ),
        _KPICard(
          title: 'Meetings',
          current: kpi.meetings,
          target: kpi.meetingsTarget,
          icon: Iconsax.calendar,
          color: AppColors.chart.purple,
        ),
        _KPICard(
          title: 'Proposals',
          current: kpi.proposals,
          target: kpi.proposalsTarget,
          icon: Iconsax.document,
          color: AppColors.chart.orange,
        ),
        _KPICard(
          title: 'Deals Closed',
          current: kpi.deals,
          target: kpi.dealsTarget,
          icon: Iconsax.medal_star,
          color: AppColors.chart.green,
        ),
      ],
    );
  }

  Widget _buildRevenueChart() {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Revenue Trend',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.dark.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 5000,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: AppColors.dark.border,
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) => Text(
                          '\$${(value / 1000).toInt()}k',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.dark.textTertiary,
                          ),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) => Text(
                          'W${value.toInt() + 1}',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.dark.textTertiary,
                          ),
                        ),
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: [
                        const FlSpot(0, 8000),
                        const FlSpot(1, 12000),
                        const FlSpot(2, 10500),
                        const FlSpot(3, 12500),
                      ],
                      isCurved: true,
                      color: AppColors.brand.primary,
                      barWidth: 3,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, bar, index) =>
                            FlDotCirclePainter(
                          radius: 4,
                          color: AppColors.brand.primary,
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
                            AppColors.brand.primary.withOpacity(0.3),
                            AppColors.brand.primary.withOpacity(0.0),
                          ],
                        ),
                      ),
                    ),
                    // Target line
                    LineChartBarData(
                      spots: [
                        const FlSpot(0, 15000),
                        const FlSpot(1, 15000),
                        const FlSpot(2, 15000),
                        const FlSpot(3, 15000),
                      ],
                      isCurved: false,
                      color: AppColors.dark.textTertiary,
                      barWidth: 2,
                      dashArray: [5, 5],
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                  minY: 0,
                  maxY: 20000,
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.05, end: 0);
  }

  Widget _buildPipelineView() {
    final leads = ref.watch(leadsProvider);

    final stages = [
      LeadStage.cold,
      LeadStage.warm,
      LeadStage.meeting,
      LeadStage.proposal,
      LeadStage.negotiation,
      LeadStage.closed,
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          _buildPipelineStats(leads),
          const SizedBox(height: AppSpacing.lg),
          ...stages.map((stage) {
            final stageLeads = leads.where((l) => l.stage == stage).toList();
            if (stageLeads.isEmpty) return const SizedBox.shrink();

            return _PipelineStage(
              stage: stage,
              leads: stageLeads,
              onLeadTap: (lead) => _showLeadDetail(lead),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPipelineStats(List<Lead> leads) {
    final totalValue = leads.fold<double>(0, (sum, lead) => sum + lead.value);
    final weightedValue = leads.fold<double>(
      0,
      (sum, lead) => sum + (lead.value * lead.probability),
    );
    final activeLeads = leads.where((l) => l.stage != LeadStage.closed).length;

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            title: 'Pipeline Value',
            value: '\$${_formatNumber(totalValue.toInt())}',
            icon: Iconsax.chart_2,
            color: AppColors.brand.primary,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _StatCard(
            title: 'Weighted',
            value: '\$${_formatNumber(weightedValue.toInt())}',
            icon: Iconsax.chart_success,
            color: AppColors.chart.green,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _StatCard(
            title: 'Active',
            value: '$activeLeads',
            icon: Iconsax.people,
            color: AppColors.chart.blue,
          ),
        ),
      ],
    ).animate().fadeIn().slideY(begin: 0.05, end: 0);
  }

  void _showAddOptions() {
    AppBottomSheet.show(
      context: context,
      title: 'Add New',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.brand.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(
                Iconsax.user_add,
                color: AppColors.brand.primary,
              ),
            ),
            title: Text(
              'Add Lead',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.dark.textPrimary,
              ),
            ),
            subtitle: Text(
              'Add a new prospect to your pipeline',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.dark.textTertiary,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              // TODO: Navigate to add lead screen
            },
          ),
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.chart.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(
                Iconsax.chart,
                color: AppColors.chart.green,
              ),
            ),
            title: Text(
              'Log KPIs',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.dark.textPrimary,
              ),
            ),
            subtitle: Text(
              'Update your weekly metrics',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.dark.textTertiary,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              // TODO: Show KPI entry sheet
            },
          ),
        ],
      ),
    );
  }

  void _showLeadDetail(Lead lead) {
    AppBottomSheet.show(
      context: context,
      title: lead.name,
      child: _LeadDetailSheet(lead: lead),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(number % 1000 == 0 ? 0 : 1)}k';
    }
    return number.toString();
  }
}

class _KPICard extends StatelessWidget {
  final String title;
  final int current;
  final int target;
  final IconData icon;
  final Color color;

  const _KPICard({
    required this.title,
    required this.current,
    required this.target,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final progress = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
    final isComplete = current >= target;

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
                const Spacer(),
                if (isComplete)
                  Icon(
                    Iconsax.tick_circle5,
                    color: AppColors.semantic.success,
                    size: 18,
                  ),
              ],
            ),
            const Spacer(),
            Text(
              title,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.dark.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$current',
                  style: AppTypography.headingMedium.copyWith(
                    color: AppColors.dark.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  '/ $target',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.dark.textTertiary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: AppColors.dark.surfaceLight,
                valueColor: AlwaysStoppedAnimation(
                  isComplete ? AppColors.semantic.success : color,
                ),
                minHeight: 4,
              ),
            ),
          ],
        ),
      ),
    ).animate(delay: 150.ms).fadeIn().scale(begin: const Offset(0.95, 0.95));
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: AppSpacing.xs),
            Text(
              value,
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.dark.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.dark.textTertiary,
                fontSize: 10,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _PipelineStage extends StatelessWidget {
  final LeadStage stage;
  final List<Lead> leads;
  final Function(Lead) onLeadTap;

  const _PipelineStage({
    required this.stage,
    required this.leads,
    required this.onLeadTap,
  });

  Color get _stageColor {
    switch (stage) {
      case LeadStage.cold:
        return AppColors.chart.blue;
      case LeadStage.warm:
        return AppColors.chart.orange;
      case LeadStage.meeting:
        return AppColors.chart.purple;
      case LeadStage.proposal:
        return AppColors.brand.primary;
      case LeadStage.negotiation:
        return AppColors.chart.yellow;
      case LeadStage.closed:
        return AppColors.chart.green;
    }
  }

  String get _stageName {
    switch (stage) {
      case LeadStage.cold:
        return 'Cold';
      case LeadStage.warm:
        return 'Warm';
      case LeadStage.meeting:
        return 'Meeting';
      case LeadStage.proposal:
        return 'Proposal';
      case LeadStage.negotiation:
        return 'Negotiation';
      case LeadStage.closed:
        return 'Closed';
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalValue = leads.fold<double>(0, (sum, lead) => sum + lead.value);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _stageColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                _stageName,
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.dark.textPrimary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.dark.surfaceLight,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                ),
                child: Text(
                  '${leads.length}',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.dark.textSecondary,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '\$${totalValue.toInt()}',
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.dark.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ...leads.asMap().entries.map((entry) => _LeadCard(
            lead: entry.value,
            color: _stageColor,
            onTap: () => onLeadTap(entry.value),
          ).animate(delay: Duration(milliseconds: entry.key * 50))
            .fadeIn()
            .slideX(begin: 0.05)),
        ],
      ),
    );
  }
}

class _LeadCard extends StatelessWidget {
  final Lead lead;
  final Color color;
  final VoidCallback onTap;

  const _LeadCard({
    required this.lead,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasFollowUp = lead.nextFollowUp != null;
    final isOverdue = hasFollowUp && lead.nextFollowUp!.isBefore(DateTime.now());

    return GestureDetector(
      onTap: () {
        HapticService.light();
        onTap();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.dark.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.dark.border),
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 40,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lead.name,
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.dark.textPrimary,
                    ),
                  ),
                  Text(
                    lead.contactName,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.dark.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${lead.value.toInt()}',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.dark.textPrimary,
                  ),
                ),
                if (hasFollowUp)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Iconsax.clock,
                        size: 12,
                        color: isOverdue
                            ? AppColors.semantic.error
                            : AppColors.dark.textTertiary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isOverdue ? 'Overdue' : 'Follow up',
                        style: AppTypography.labelSmall.copyWith(
                          color: isOverdue
                              ? AppColors.semantic.error
                              : AppColors.dark.textTertiary,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(
              Iconsax.arrow_right_3,
              size: 16,
              color: AppColors.dark.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _LeadDetailSheet extends StatelessWidget {
  final Lead lead;

  const _LeadDetailSheet({required this.lead});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _DetailRow(
          icon: Iconsax.user,
          label: 'Contact',
          value: lead.contactName,
        ),
        _DetailRow(
          icon: Iconsax.sms,
          label: 'Email',
          value: lead.email,
        ),
        _DetailRow(
          icon: Iconsax.money,
          label: 'Deal Value',
          value: '\$${lead.value.toInt()}',
        ),
        _DetailRow(
          icon: Iconsax.chart,
          label: 'Probability',
          value: '${(lead.probability * 100).toInt()}%',
        ),
        if (lead.notes != null)
          _DetailRow(
            icon: Iconsax.note,
            label: 'Notes',
            value: lead.notes!,
          ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Log Activity',
                icon: Iconsax.add,
                variant: AppButtonVariant.secondary,
                onPressed: () {},
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: AppButton(
                label: 'Move Stage',
                icon: Iconsax.arrow_right,
                onPressed: () {},
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.dark.textTertiary),
          const SizedBox(width: AppSpacing.md),
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.dark.textTertiary,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.dark.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
