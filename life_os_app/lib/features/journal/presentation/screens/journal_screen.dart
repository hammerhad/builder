import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../shared/domain/models/journal_model.dart';

// Sample data
final journalEntriesProvider = StateProvider<List<JournalEntry>>((ref) => [
  JournalEntry(
    id: '1',
    date: DateTime.now().subtract(const Duration(days: 0)),
    content: 'Had a productive day at work. Finally shipped the new feature that we\'ve been working on for weeks. The team celebrated with pizza!',
    mood: 4,
    tags: ['work', 'achievement', 'team'],
    gratitude: ['My supportive team', 'Good health', 'Beautiful weather'],
  ),
  JournalEntry(
    id: '2',
    date: DateTime.now().subtract(const Duration(days: 1)),
    content: 'Feeling a bit tired today. Didn\'t sleep well last night. Going to try to get to bed earlier tonight.',
    mood: 2,
    tags: ['health', 'sleep'],
    gratitude: ['Coffee', 'Comfortable home'],
  ),
  JournalEntry(
    id: '3',
    date: DateTime.now().subtract(const Duration(days: 2)),
    content: 'Weekend vibes! Went hiking with friends. The view from the top was absolutely breathtaking. Need to do this more often.',
    mood: 5,
    tags: ['outdoor', 'friends', 'exercise'],
    gratitude: ['Good friends', 'Nature', 'Free time'],
  ),
]);

class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  DateTime _selectedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final entries = ref.watch(journalEntriesProvider);

    return Scaffold(
      backgroundColor: AppColors.dark.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildMonthSelector()),
            SliverToBoxAdapter(child: _buildMoodSummary(entries)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Text(
                  'Recent Entries',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.dark.textPrimary,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final entry = entries[index];
                    return _JournalEntryCard(
                      entry: entry,
                      onTap: () => _showEntryDetail(entry),
                    ).animate(delay: Duration(milliseconds: index * 50))
                      .fadeIn()
                      .slideX(begin: 0.05, end: 0);
                  },
                  childCount: entries.length,
                ),
              ),
            ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateEntry(),
        backgroundColor: AppColors.brand.primary,
        icon: const Icon(Iconsax.edit, color: Colors.white),
        label: Text(
          'Write',
          style: AppTypography.labelMedium.copyWith(color: Colors.white),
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
                  AppColors.chart.purple,
                  AppColors.chart.blue,
                ],
              ),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: const Icon(
              Iconsax.book5,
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
                  'Journal',
                  style: AppTypography.headingMedium.copyWith(
                    color: AppColors.dark.textPrimary,
                  ),
                ),
                Text(
                  'Reflect & grow',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.dark.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              Iconsax.search_normal,
              color: AppColors.dark.textSecondary,
            ),
            onPressed: () {},
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.1, end: 0);
  }

  Widget _buildMonthSelector() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _selectedMonth = DateTime(
                  _selectedMonth.year,
                  _selectedMonth.month - 1,
                );
              });
              HapticService.light();
            },
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.dark.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(
                Iconsax.arrow_left_2,
                color: AppColors.dark.textSecondary,
                size: 18,
              ),
            ),
          ),
          Expanded(
            child: Text(
              DateFormat('MMMM yyyy').format(_selectedMonth),
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.dark.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                _selectedMonth = DateTime(
                  _selectedMonth.year,
                  _selectedMonth.month + 1,
                );
              });
              HapticService.light();
            },
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.dark.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(
                Iconsax.arrow_right_3,
                color: AppColors.dark.textSecondary,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodSummary(List<JournalEntry> entries) {
    final avgMood = entries.isNotEmpty
        ? entries.map((e) => e.mood).reduce((a, b) => a + b) / entries.length
        : 0.0;

    final moodCounts = <int, int>{};
    for (final entry in entries) {
      moodCounts[entry.mood] = (moodCounts[entry.mood] ?? 0) + 1;
    }

    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.getMoodColor(avgMood.round()).withOpacity(0.2),
            AppColors.dark.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: AppColors.getMoodColor(avgMood.round()).withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mood This Month',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.dark.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Text(
                          _getMoodEmoji(avgMood.round()),
                          style: const TextStyle(fontSize: 32),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getMoodLabel(avgMood.round()),
                              style: AppTypography.headingSmall.copyWith(
                                color: AppColors.dark.textPrimary,
                              ),
                            ),
                            Text(
                              'Avg: ${avgMood.toStringAsFixed(1)}/5',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.dark.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.dark.background,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Column(
                  children: [
                    Text(
                      '${entries.length}',
                      style: AppTypography.displaySmall.copyWith(
                        color: AppColors.dark.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'entries',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.dark.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          // Mood distribution
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(5, (index) {
              final mood = index + 1;
              final count = moodCounts[mood] ?? 0;
              final maxCount = moodCounts.values.isNotEmpty
                  ? moodCounts.values.reduce((a, b) => a > b ? a : b)
                  : 1;
              final height = count > 0 ? (count / maxCount) * 40 + 10 : 10;

              return Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 40,
                    height: height.toDouble(),
                    decoration: BoxDecoration(
                      color: AppColors.getMoodColor(mood).withOpacity(0.8),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _getMoodEmoji(mood),
                    style: const TextStyle(fontSize: 16),
                  ),
                  Text(
                    '$count',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.dark.textTertiary,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.05, end: 0);
  }

  String _getMoodEmoji(int mood) {
    switch (mood) {
      case 1:
        return '😔';
      case 2:
        return '😕';
      case 3:
        return '😐';
      case 4:
        return '😊';
      case 5:
        return '😄';
      default:
        return '😐';
    }
  }

  String _getMoodLabel(int mood) {
    switch (mood) {
      case 1:
        return 'Struggling';
      case 2:
        return 'Low';
      case 3:
        return 'Neutral';
      case 4:
        return 'Good';
      case 5:
        return 'Great';
      default:
        return 'Neutral';
    }
  }

  void _showEntryDetail(JournalEntry entry) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _EntryDetailSheet(entry: entry),
    );
  }

  void _showCreateEntry() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const _CreateEntrySheet(),
    );
  }
}

class _JournalEntryCard extends StatelessWidget {
  final JournalEntry entry;
  final VoidCallback onTap;

  const _JournalEntryCard({
    required this.entry,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isToday = DateUtils.isSameDay(entry.date, DateTime.now());

    return GestureDetector(
      onTap: () {
        HapticService.light();
        onTap();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.dark.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: isToday
                ? AppColors.brand.primary.withOpacity(0.3)
                : AppColors.dark.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.getMoodColor(entry.mood).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Center(
                    child: Text(
                      _getMoodEmoji(entry.mood),
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isToday
                            ? 'Today'
                            : DateFormat('EEEE, MMM d').format(entry.date),
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.dark.textPrimary,
                        ),
                      ),
                      Text(
                        DateFormat('h:mm a').format(entry.date),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.dark.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Iconsax.arrow_right_3,
                  color: AppColors.dark.textTertiary,
                  size: 18,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              entry.content,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.dark.textSecondary,
                height: 1.5,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            if (entry.tags.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: entry.tags.map((tag) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.dark.surfaceLight,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  ),
                  child: Text(
                    '#$tag',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.dark.textTertiary,
                    ),
                  ),
                )).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getMoodEmoji(int mood) {
    switch (mood) {
      case 1:
        return '😔';
      case 2:
        return '😕';
      case 3:
        return '😐';
      case 4:
        return '😊';
      case 5:
        return '😄';
      default:
        return '😐';
    }
  }
}

class _EntryDetailSheet extends StatelessWidget {
  final JournalEntry entry;

  const _EntryDetailSheet({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: AppColors.dark.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.dark.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.getMoodColor(entry.mood).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Center(
                    child: Text(
                      _getMoodEmoji(entry.mood),
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('EEEE, MMMM d').format(entry.date),
                        style: AppTypography.headingSmall.copyWith(
                          color: AppColors.dark.textPrimary,
                        ),
                      ),
                      Text(
                        DateFormat('yyyy • h:mm a').format(entry.date),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.dark.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Iconsax.edit_2,
                    color: AppColors.dark.textSecondary,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          Divider(color: AppColors.dark.border, height: 1),
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.content,
                    style: AppTypography.bodyLarge.copyWith(
                      color: AppColors.dark.textPrimary,
                      height: 1.6,
                    ),
                  ),
                  if (entry.gratitude.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      children: [
                        Icon(
                          Iconsax.heart,
                          color: AppColors.semantic.error,
                          size: 18,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Gratitude',
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.dark.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ...entry.gratitude.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: AppColors.semantic.error,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            item,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.dark.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    )),
                  ],
                  if (entry.tags.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xl),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: entry.tags.map((tag) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brand.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                        ),
                        child: Text(
                          '#$tag',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.brand.primary,
                          ),
                        ),
                      )).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getMoodEmoji(int mood) {
    switch (mood) {
      case 1:
        return '😔';
      case 2:
        return '😕';
      case 3:
        return '😐';
      case 4:
        return '😊';
      case 5:
        return '😄';
      default:
        return '😐';
    }
  }
}

class _CreateEntrySheet extends ConsumerStatefulWidget {
  const _CreateEntrySheet();

  @override
  ConsumerState<_CreateEntrySheet> createState() => _CreateEntrySheetState();
}

class _CreateEntrySheetState extends ConsumerState<_CreateEntrySheet> {
  final _contentController = TextEditingController();
  final _gratitudeControllers = <TextEditingController>[
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];
  int _selectedMood = 3;
  final _tags = <String>[];

  @override
  void dispose() {
    _contentController.dispose();
    for (final controller in _gratitudeControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _saveEntry() {
    if (_contentController.text.isEmpty) return;

    final entry = JournalEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      content: _contentController.text,
      mood: _selectedMood,
      tags: _tags,
      gratitude: _gratitudeControllers
          .map((c) => c.text)
          .where((t) => t.isNotEmpty)
          .toList(),
    );

    final entries = ref.read(journalEntriesProvider);
    ref.read(journalEntriesProvider.notifier).state = [entry, ...entries];

    HapticService.success();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: AppColors.dark.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.dark.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.dark.textSecondary,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'New Entry',
                  style: AppTypography.headingSmall.copyWith(
                    color: AppColors.dark.textPrimary,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: _saveEntry,
                  child: Text(
                    'Save',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.brand.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(color: AppColors.dark.border, height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How are you feeling?',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.dark.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildMoodSelector(),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'What\'s on your mind?',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.dark.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _contentController,
                    maxLines: 6,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.dark.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Write your thoughts...',
                      hintStyle: AppTypography.bodyMedium.copyWith(
                        color: AppColors.dark.textTertiary,
                      ),
                      filled: true,
                      fillColor: AppColors.dark.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      Icon(
                        Iconsax.heart,
                        color: AppColors.semantic.error,
                        size: 18,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Gratitude (optional)',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.dark.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...List.generate(3, (index) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: TextField(
                      controller: _gratitudeControllers[index],
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.dark.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'I\'m grateful for...',
                        hintStyle: AppTypography.bodyMedium.copyWith(
                          color: AppColors.dark.textTertiary,
                        ),
                        prefixIcon: Icon(
                          Iconsax.heart5,
                          color: AppColors.semantic.error.withOpacity(0.5),
                          size: 18,
                        ),
                        filled: true,
                        fillColor: AppColors.dark.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                      ),
                    ),
                  )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(5, (index) {
        final mood = index + 1;
        final isSelected = mood == _selectedMood;

        return GestureDetector(
          onTap: () {
            setState(() => _selectedMood = mood);
            HapticService.light();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: isSelected ? 60 : 50,
            height: isSelected ? 60 : 50,
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.getMoodColor(mood).withOpacity(0.2)
                  : AppColors.dark.background,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(
                color: isSelected
                    ? AppColors.getMoodColor(mood)
                    : AppColors.dark.border,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Center(
              child: Text(
                _getMoodEmoji(mood),
                style: TextStyle(fontSize: isSelected ? 28 : 24),
              ),
            ),
          ),
        );
      }),
    );
  }

  String _getMoodEmoji(int mood) {
    switch (mood) {
      case 1:
        return '😔';
      case 2:
        return '😕';
      case 3:
        return '😐';
      case 4:
        return '😊';
      case 5:
        return '😄';
      default:
        return '😐';
    }
  }
}
