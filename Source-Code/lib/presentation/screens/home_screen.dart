import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/opposite_pair.dart';
import '../widgets/oppora_scope.dart';
import '../widgets/section_header.dart';
import '../widgets/word_pair_card.dart';
import 'daily_word_screen.dart';
import 'fill_blank_screen.dart';
import 'leaderboard_screen.dart';
import 'matching_game_screen.dart';
import 'profile_screen.dart';
import 'speed_challenge_screen.dart';
import 'true_false_screen.dart';
import 'word_detail_screen.dart';
import 'word_scramble_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _greetingText() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _submitSearch(String value) {
    final controller = OpporaScope.of(context);
    controller.setSearchQuery(value.trim());
    controller.setSelectedCategory(null);
    controller.setSelectedDifficulty(null);
    controller.setTabIndex(1);
    _searchController.clear();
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

  @override
  Widget build(BuildContext context) {
    final controller = OpporaScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dailyPair = controller.dailyPair;
    final categories = controller.categories;
    final recentPairs = controller.recentPairs;
    final previewPairs = recentPairs.isNotEmpty
        ? recentPairs.take(3).toList()
        : controller.allPairs.take(3).toList();
    final columns = Responsive.gridColumns(context, max: 3);

    return SafeArea(
      child: ListView(
        padding: Responsive.pagePadding(context),
        children: [
          ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Greeting Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF5B21B6),
                            Color(0xFF7C3AED),
                            AppTheme.oppositeAccent,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF6D28D9).withValues(alpha: 0.25),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.swap_horiz_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_greetingText()}, Learner',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Ready to expand your vocabulary today?',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    _StreakChip(days: controller.progress.streakDays),
                    const SizedBox(width: AppSpacing.xs),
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
                    const SizedBox(width: AppSpacing.xs),
                    IconButton.filledTonal(
                      tooltip: 'Leaderboard',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const LeaderboardScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.emoji_events_outlined),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    IconButton.filledTonal(
                      tooltip: 'Profile',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ProfileScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.person_outline_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // 2. Dashboard Search Bar
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: _submitSearch,
                  decoration: InputDecoration(
                    hintText: 'Search opposite words, meanings, examples…',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: IconButton(
                      tooltip: 'Search',
                      onPressed: () => _submitSearch(_searchController.text),
                      icon: Icon(
                        Icons.arrow_forward_rounded,
                        color: colors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // 3. Daily Word Pair Hero Card
                _DailySpotlightCard(
                  pair: dailyPair,
                  isSaved: controller.isSaved(dailyPair.id),
                  onStudy: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const DailyWordScreen(),
                    ),
                  ),
                  onToggleSaved: () => controller.toggleSaved(dailyPair.id),
                ),
                const SizedBox(height: AppSpacing.md),

                // 4. Progress & Streak Card
                _ProgressOverviewCard(
                  todayCount: controller.todayStudiedCount,
                  dailyGoal: controller.dailyGoal,
                  dailyProgress: controller.dailyGoalProgress,
                  masteredCount: controller.progress.masteredIds.length,
                  totalCount: controller.allPairs.length,
                  savedCount: controller.progress.savedIds.length,
                  streakDays: controller.progress.streakDays,
                  averageQuiz: controller.progress.quizHistory.isEmpty
                      ? null
                      : controller.averageQuizPercentage,
                ),
                const SizedBox(height: AppSpacing.md),

                // 5. Daily Challenge Card
                _DailyChallengeCard(
                  pair: dailyPair,
                  onStartQuiz: () => controller.setTabIndex(3),
                  onPracticeCards: () => controller.setTabIndex(2),
                  onMatchGame: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const MatchingGameScreen(),
                    ),
                  ),
                  onFillBlank: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const FillBlankScreen(),
                    ),
                  ),
                  onWordScramble: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const WordScrambleScreen(),
                    ),
                  ),
                  onTrueFalse: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const TrueFalseScreen(),
                    ),
                  ),
                  onSpeedChallenge: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SpeedChallengeScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // 6. Learning Levels (Beginner → Intermediate → Advanced)
                SectionHeader(
                  title: 'Learning Levels',
                  subtitle: 'Unlock higher levels through daily practice',
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final level in WordDifficulty.values) ...[
                  _LearningLevelCard(
                    level: level,
                    isUnlocked: controller.isLevelUnlocked(level),
                    totalPairs: controller.pairsForDifficulty(level).length,
                    masteredPairs: controller.masteredCountForDifficulty(level),
                    unlockProgress: controller.levelUnlockProgress(level),
                    requirementText: controller.levelUnlockRequirement(level),
                    onTap: () {
                      if (controller.isLevelUnlocked(level)) {
                        controller.openDifficultyInExplore(level);
                      } else {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                '${level.label} is locked: ${controller.levelUnlockRequirement(level)}',
                              ),
                              action: SnackBarAction(
                                label: 'Practice',
                                onPressed: () => controller.setTabIndex(3),
                              ),
                            ),
                          );
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
                const SizedBox(height: AppSpacing.lg),

                // 7. Learning Categories
                SectionHeader(
                  title: 'Learning Categories',
                  subtitle: '${categories.length} topics • ${controller.allPairs.length} opposite pairs',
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
                    mainAxisExtent: 146,
                  ),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final total = controller.pairsForCategory(category).length;
                    final mastered = controller.masteredCountForCategory(category);
                    final progress = total == 0 ? 0.0 : mastered / total;
                    final tint = _categoryColor(category);

                    return Card(
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                        side: BorderSide(
                          color: tint.withValues(alpha: 0.24),
                          width: 1.2,
                        ),
                      ),
                      child: InkWell(
                        onTap: () => controller.openCategoryInExplore(category),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                tint.withValues(alpha: 0.09),
                                tint.withValues(alpha: 0.02),
                              ],
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(9),
                                    decoration: BoxDecoration(
                                      color: tint.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      _categoryIcon(category),
                                      color: tint,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: tint.withValues(alpha: 0.12),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        '$total pairs',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: tint,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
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
                                      fontWeight: FontWeight.w800,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$mastered of $total mastered',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: LinearProgressIndicator(
                                      value: progress,
                                      minHeight: 5,
                                      color: tint,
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
                const SizedBox(height: AppSpacing.lg),

                // 7. Recently Studied Words
                SectionHeader(
                  title: 'Recently Studied Words',
                  subtitle: recentPairs.isNotEmpty
                      ? 'Pick up right where you left off'
                      : 'Popular opposite pairs to get you started',
                  actionLabel: 'Browse all',
                  onAction: () => controller.setTabIndex(1),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final pair in previewPairs) ...[
                  WordPairCard(
                    pair: pair,
                    isSaved: controller.isSaved(pair.id),
                    isMastered: controller.isMastered(pair.id),
                    onTap: () => _openDetail(
                      context,
                      pair,
                      recentPairs.isNotEmpty ? recentPairs : controller.allPairs,
                    ),
                    onToggleSaved: () => controller.toggleSaved(pair.id),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _categoryIcon(String category) {
    return switch (category) {
      'Emotions' => Icons.mood_rounded,
      'Nature' => Icons.park_outlined,
      'Education' => Icons.school_outlined,
      'Personality' => Icons.diversity_3_outlined,
      'Daily Life' => Icons.wb_sunny_outlined,
      'Action' => Icons.bolt_rounded,
      'Size' => Icons.straighten_rounded,
      'Time' => Icons.schedule_rounded,
      'Colours' => Icons.palette_outlined,
      _ => Icons.menu_book_rounded,
    };
  }

  Color _categoryColor(String category) {
    return switch (category) {
      'Emotions' => const Color(0xFFE56B4E),
      'Nature' => const Color(0xFF15803D),
      'Education' => const Color(0xFF4F46E5),
      'Personality' => const Color(0xFF9333EA),
      'Daily Life' => const Color(0xFF6D28D9),
      'Action' => const Color(0xFF2563EB),
      'Size' => const Color(0xFF0E9F8E),
      'Time' => const Color(0xFFD97706),
      'Colours' => const Color(0xFFDB2777),
      _ => const Color(0xFF6D28D9),
    };
  }
}

class _StreakChip extends StatelessWidget {
  const _StreakChip({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.highlightAccent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_fire_department_rounded,
            size: 16,
            color: AppTheme.highlightAccent,
          ),
          const SizedBox(width: 3),
          Text(
            '${days}d',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppTheme.highlightAccent,
            ),
          ),
        ],
      ),
    );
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

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF4C1D95),
            Color(0xFF7C3AED),
            AppTheme.oppositeAccent,
          ],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5B21B6).withValues(alpha: 0.24),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'WORD PAIR OF THE DAY',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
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
          const SizedBox(height: AppSpacing.sm),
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
                  color: Colors.white.withValues(alpha: 0.22),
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
              color: Colors.white.withValues(alpha: 0.92),
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: onStudy,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF5B21B6),
            ),
            icon: const Icon(Icons.calendar_month_rounded),
            label: const Text('Daily word & calendar'),
          ),
        ],
      ),
    );
  }
}

class _ProgressOverviewCard extends StatelessWidget {
  const _ProgressOverviewCard({
    required this.todayCount,
    required this.dailyGoal,
    required this.dailyProgress,
    required this.masteredCount,
    required this.totalCount,
    required this.savedCount,
    required this.streakDays,
    required this.averageQuiz,
  });

  final int todayCount;
  final int dailyGoal;
  final double dailyProgress;
  final int masteredCount;
  final int totalCount;
  final int savedCount;
  final int streakDays;
  final int? averageQuiz;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final pct = (dailyProgress * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 58,
                  height: 58,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: dailyProgress,
                        strokeWidth: 6,
                        backgroundColor: colors.surfaceContainerHighest,
                        color: const Color(0xFF6D28D9),
                      ),
                      Text(
                        '$pct%',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF6D28D9),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Learning Progress',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$todayCount of $dailyGoal daily pairs completed',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: dailyProgress,
                          minHeight: 6,
                          color: const Color(0xFF6D28D9),
                          backgroundColor: colors.surfaceContainerHighest,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _MiniProgressStat(
                    icon: Icons.verified_rounded,
                    color: AppTheme.successColor,
                    value: '$masteredCount/$totalCount',
                    label: 'Mastered',
                  ),
                ),
                Expanded(
                  child: _MiniProgressStat(
                    icon: Icons.bookmark_rounded,
                    color: AppTheme.highlightAccent,
                    value: '$savedCount',
                    label: 'Saved',
                  ),
                ),
                Expanded(
                  child: _MiniProgressStat(
                    icon: Icons.local_fire_department_rounded,
                    color: const Color(0xFF6D28D9),
                    value: '${streakDays}d',
                    label: 'Streak',
                  ),
                ),
                Expanded(
                  child: _MiniProgressStat(
                    icon: Icons.quiz_rounded,
                    color: AppTheme.oppositeAccent,
                    value: averageQuiz == null ? '—' : '$averageQuiz%',
                    label: 'Quiz Avg',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniProgressStat extends StatelessWidget {
  const _MiniProgressStat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _LearningLevelCard extends StatelessWidget {
  const _LearningLevelCard({
    required this.level,
    required this.isUnlocked,
    required this.totalPairs,
    required this.masteredPairs,
    required this.unlockProgress,
    required this.requirementText,
    required this.onTap,
  });

  final WordDifficulty level;
  final bool isUnlocked;
  final int totalPairs;
  final int masteredPairs;
  final double unlockProgress;
  final String requirementText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (IconData icon, Color tint) = switch (level) {
      WordDifficulty.beginner => (
          Icons.eco_outlined,
          AppTheme.successColor,
        ),
      WordDifficulty.intermediate => (
          Icons.trending_up_rounded,
          AppTheme.oppositeAccent,
        ),
      WordDifficulty.advanced => (
          Icons.workspace_premium_rounded,
          const Color(0xFF6D28D9),
        ),
    };

    final displayColor = isUnlocked ? tint : colors.onSurfaceVariant;
    final barValue = isUnlocked
        ? (totalPairs == 0 ? 0.0 : masteredPairs / totalPairs)
        : unlockProgress;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(
          color: isUnlocked
              ? tint.withValues(alpha: 0.32)
              : colors.outlineVariant.withValues(alpha: 0.55),
          width: isUnlocked ? 1.3 : 1.0,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: displayColor.withValues(alpha: isUnlocked ? 0.14 : 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  isUnlocked ? icon : Icons.lock_outline_rounded,
                  color: displayColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          level.label,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: isUnlocked
                                ? colors.onSurface
                                : colors.onSurfaceVariant,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: displayColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            isUnlocked ? '$totalPairs pairs' : 'Locked',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: displayColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isUnlocked
                          ? '$masteredPairs of $totalPairs mastered'
                          : requirementText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: barValue,
                        minHeight: 5,
                        color: isUnlocked ? tint : colors.outline,
                        backgroundColor: colors.surfaceContainerHighest,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                isUnlocked
                    ? Icons.chevron_right_rounded
                    : Icons.lock_clock_outlined,
                color: displayColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DailyChallengeCard extends StatelessWidget {
  const _DailyChallengeCard({
    required this.pair,
    required this.onStartQuiz,
    required this.onPracticeCards,
    required this.onMatchGame,
    required this.onFillBlank,
    required this.onWordScramble,
    required this.onTrueFalse,
    required this.onSpeedChallenge,
  });

  final OppositePair pair;
  final VoidCallback onStartQuiz;
  final VoidCallback onPracticeCards;
  final VoidCallback onMatchGame;
  final VoidCallback onFillBlank;
  final VoidCallback onWordScramble;
  final VoidCallback onTrueFalse;
  final VoidCallback onSpeedChallenge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      color: AppTheme.highlightAccent.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(
          color: AppTheme.highlightAccent.withValues(alpha: 0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.highlightAccent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    color: AppTheme.highlightAccent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily Challenge',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Complete a 5-question quiz to keep your streak alive',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                FilledButton.icon(
                  onPressed: onStartQuiz,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.highlightAccent,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.quiz_rounded, size: 18),
                  label: const Text('Start Daily Quiz'),
                ),
                OutlinedButton.icon(
                  onPressed: onPracticeCards,
                  icon: const Icon(Icons.style_rounded, size: 18),
                  label: const Text('Flip Flashcards'),
                ),
                FilledButton.tonalIcon(
                  onPressed: onMatchGame,
                  icon: const Icon(Icons.extension_rounded, size: 18),
                  label: const Text('Match Game'),
                ),
                OutlinedButton.icon(
                  onPressed: onFillBlank,
                  icon: const Icon(Icons.edit_note_rounded, size: 18),
                  label: const Text('Fill in the Blank'),
                ),
                FilledButton.tonalIcon(
                  onPressed: onWordScramble,
                  icon: const Icon(Icons.sort_by_alpha_rounded, size: 18),
                  label: const Text('Word Scramble'),
                ),
                OutlinedButton.icon(
                  onPressed: onTrueFalse,
                  icon: const Icon(Icons.fact_check_outlined, size: 18),
                  label: const Text('True / False'),
                ),
                FilledButton.tonalIcon(
                  onPressed: onSpeedChallenge,
                  icon: const Icon(Icons.timer_rounded, size: 18),
                  label: const Text('60s Challenge'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
