import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/opposite_pair.dart';
import '../widgets/oppora_scope.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_metric_card.dart';
import '../widgets/word_pair_card.dart';
import 'word_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = OpporaScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dailyPair = controller.dailyPair;
    final categories = controller.categories;
    final recentPairs = controller.recentPairs;
    final columns = Responsive.gridColumns(context, max: 3);

    return SafeArea(
      child: ListView(
        padding: Responsive.pagePadding(context),
        children: [
          ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [colors.primary, AppTheme.oppositeAccent],
                        ),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                      child: const Icon(
                        Icons.swap_horiz_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppConstants.appName,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                            ),
                          ),
                          Text(
                            AppConstants.appTagline,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Toggle theme',
                      onPressed: () {
                        final isDark = theme.brightness == Brightness.dark;
                        controller.setThemeMode(
                          isDark ? ThemeMode.light : ThemeMode.dark,
                        );
                      },
                      icon: Icon(
                        theme.brightness == Brightness.dark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Daily spotlight hero card
                _DailySpotlightCard(
                  pair: dailyPair,
                  isSaved: controller.isSaved(dailyPair.id),
                  onStudy: () => _openDetail(context, dailyPair, controller.allPairs),
                  onToggleSaved: () => controller.toggleSaved(dailyPair.id),
                ),
                const SizedBox(height: AppSpacing.md),

                // Daily goal progress bar
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.local_fire_department_rounded,
                              color: AppTheme.highlightAccent,
                              size: 22,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                'Daily Learning Goal',
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            Text(
                              '${controller.todayStudiedCount} / ${controller.dailyGoal} pairs',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: colors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: controller.dailyGoalProgress,
                            minHeight: 8,
                            backgroundColor: colors.surfaceContainerHighest,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Metrics row
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 560;
                    final cards = [
                      StatMetricCard(
                        label: 'Mastered',
                        value:
                            '${controller.progress.masteredIds.length}/${controller.allPairs.length}',
                        icon: Icons.verified_rounded,
                        accentColor: AppTheme.successColor,
                      ),
                      StatMetricCard(
                        label: 'Saved Pairs',
                        value: '${controller.progress.savedIds.length}',
                        icon: Icons.bookmark_rounded,
                        accentColor: AppTheme.highlightAccent,
                      ),
                      StatMetricCard(
                        label: 'Streak',
                        value: '${controller.progress.streakDays}d',
                        icon: Icons.local_fire_department_rounded,
                        accentColor: colors.primary,
                      ),
                      StatMetricCard(
                        label: 'Quiz Avg',
                        value: controller.progress.quizHistory.isEmpty
                            ? '—'
                            : '${controller.averageQuizPercentage}%',
                        icon: Icons.quiz_rounded,
                        accentColor: AppTheme.oppositeAccent,
                      ),
                    ];

                    if (isWide) {
                      return Row(
                        children: [
                          for (int i = 0; i < cards.length; i++) ...[
                            Expanded(child: cards[i]),
                            if (i < cards.length - 1)
                              const SizedBox(width: AppSpacing.sm),
                          ],
                        ],
                      );
                    }
                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: cards[0]),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(child: cards[1]),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Expanded(child: cards[2]),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(child: cards[3]),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.lg),

                // Quick practice actions
                SectionHeader(
                  title: 'Quick Practice',
                  subtitle: 'Choose a focused activity to reinforce opposites',
                ),
                const SizedBox(height: AppSpacing.sm),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final actionCards = [
                      _QuickActionTile(
                        title: 'Search Words',
                        subtitle: 'Browse 60+ pairs with examples',
                        icon: Icons.search_rounded,
                        color: colors.primary,
                        onTap: () => controller.setTabIndex(1),
                      ),
                      _QuickActionTile(
                        title: 'Flashcards',
                        subtitle: 'Active recall flip practice',
                        icon: Icons.style_rounded,
                        color: AppTheme.oppositeAccent,
                        onTap: () => controller.setTabIndex(2),
                      ),
                      _QuickActionTile(
                        title: 'Take a Quiz',
                        subtitle: 'Test meaning & context clues',
                        icon: Icons.quiz_rounded,
                        color: AppTheme.highlightAccent,
                        onTap: () => controller.setTabIndex(3),
                      ),
                    ];

                    if (constraints.maxWidth >= 680) {
                      return Row(
                        children: [
                          for (int i = 0; i < actionCards.length; i++) ...[
                            Expanded(child: actionCards[i]),
                            if (i < actionCards.length - 1)
                              const SizedBox(width: AppSpacing.sm),
                          ],
                        ],
                      );
                    }
                    return Column(
                      children: [
                        for (int i = 0; i < actionCards.length; i++) ...[
                          actionCards[i],
                          if (i < actionCards.length - 1)
                            const SizedBox(height: AppSpacing.xs),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.lg),

                // Categories grid
                SectionHeader(
                  title: 'Explore Categories',
                  actionLabel: 'View all',
                  onAction: () {
                    controller.clearExploreFilters();
                    controller.setTabIndex(1);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: categories.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns == 1 ? 2 : columns,
                    crossAxisSpacing: AppSpacing.sm,
                    mainAxisSpacing: AppSpacing.sm,
                    childAspectRatio: columns == 1 ? 1.55 : 1.9,
                  ),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final total = controller.pairsForCategory(category).length;
                    final mastered = controller.masteredCountForCategory(category);
                    final progress = total == 0 ? 0.0 : mastered / total;

                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => controller.openCategoryInExplore(category),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    _categoryIcon(category),
                                    color: colors.primary,
                                    size: 20,
                                  ),
                                  const Spacer(),
                                  Text(
                                    '$mastered/$total',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    category,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: LinearProgressIndicator(
                                      value: progress,
                                      minHeight: 5,
                                      backgroundColor:
                                          colors.surfaceContainerHighest,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),

                // Recently studied
                if (recentPairs.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  SectionHeader(
                    title: 'Recently Studied',
                    subtitle: 'Pick up where you left off',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final pair in recentPairs.take(3)) ...[
                    WordPairCard(
                      pair: pair,
                      isSaved: controller.isSaved(pair.id),
                      isMastered: controller.isMastered(pair.id),
                      onTap: () => _openDetail(context, pair, recentPairs),
                      onToggleSaved: () => controller.toggleSaved(pair.id),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openDetail(
    BuildContext context,
    OppositePair pair,
    List<OppositePair> sequence,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WordDetailScreen(
          initialPair: pair,
          pairSequence: sequence,
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    return switch (category) {
      'Everyday' => Icons.wb_sunny_outlined,
      'Emotions' => Icons.mood_rounded,
      'Size & Space' => Icons.straighten_rounded,
      'Actions' => Icons.bolt_rounded,
      'Thinking & Study' => Icons.psychology_outlined,
      'Academic' => Icons.school_outlined,
      _ => Icons.menu_book_rounded,
    };
  }
}

class _DailySpotlightCard extends StatelessWidget {
  const _DailySpotlightCard({
    required this.pair,
    required this.isSaved,
    required this.onStudy,
    required this.onToggleSaved,
  });

  final OppositePair pair;
  final bool isSaved;
  final VoidCallback onStudy;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.primary,
            const Color(0xFF283A9D),
            AppTheme.oppositeAccent,
          ],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'WORD PAIR OF THE DAY',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: isSaved ? 'Remove bookmark' : 'Save pair',
                onPressed: onToggleSaved,
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Text(
                pair.word,
                style: theme.textTheme.headlineLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.swap_horiz_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              Text(
                pair.opposite,
                style: theme.textTheme.headlineLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '“${pair.wordExample}”',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: onStudy,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: colors.primary,
            ),
            icon: const Icon(Icons.auto_stories_rounded),
            label: const Text('Study examples & tip'),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
