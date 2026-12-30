import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../widgets/oppora_scope.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = OpporaScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final studiedCount = controller.progress.studiedIds.length;
    final masteredCount = controller.progress.masteredIds.length;
    final quizzesCompleted = controller.progress.quizHistory.length;
    final streakDays = controller.progress.streakDays;
    final totalQuizCorrect = controller.progress.quizHistory.fold<int>(
      0,
      (sum, r) => sum + r.score,
    );
    final userWeeklyPoints =
        (masteredCount * 50) + (studiedCount * 10) + (totalQuizCorrect * 15);
    final userDailyPoints =
        (controller.todayStudiedCount * 20) + (quizzesCompleted > 0 ? 35 : 0);

    final dailyEntries = _buildRanking(
      userPoints: userDailyPoints,
      userStreak: streakDays,
      peers: const [
        _LeaderboardEntry(
          name: 'Aarav K.',
          points: 260,
          streak: 14,
          badge: 'Streak Star',
        ),
        _LeaderboardEntry(
          name: 'Maya R.',
          points: 210,
          streak: 9,
          badge: 'Quiz Pro',
        ),
        _LeaderboardEntry(
          name: 'Noah L.',
          points: 180,
          streak: 7,
          badge: 'Fast Learner',
        ),
        _LeaderboardEntry(
          name: 'Priya S.',
          points: 120,
          streak: 5,
          badge: 'Word Builder',
        ),
        _LeaderboardEntry(
          name: 'Lucas M.',
          points: 80,
          streak: 3,
          badge: 'Explorer',
        ),
      ],
    );

    final weeklyEntries = _buildRanking(
      userPoints: userWeeklyPoints,
      userStreak: streakDays,
      peers: const [
        _LeaderboardEntry(
          name: 'Maya R.',
          points: 1480,
          streak: 18,
          badge: 'Master Mind',
        ),
        _LeaderboardEntry(
          name: 'Aarav K.',
          points: 1290,
          streak: 14,
          badge: 'Quiz Champion',
        ),
        _LeaderboardEntry(
          name: 'Sophia T.',
          points: 960,
          streak: 11,
          badge: '7-Day Streak',
        ),
        _LeaderboardEntry(
          name: 'Noah L.',
          points: 720,
          streak: 7,
          badge: 'Rising Scholar',
        ),
        _LeaderboardEntry(
          name: 'Priya S.',
          points: 450,
          streak: 5,
          badge: 'Word Collector',
        ),
      ],
    );

    final badges = <_MilestoneBadge>[
      _MilestoneBadge(
        category: 'Learning',
        title: 'First 5 Pairs',
        subtitle: 'Study 5 opposite pairs',
        icon: Icons.menu_book_rounded,
        color: const Color(0xFF6D28D9),
        unlocked: studiedCount >= 5,
        progress: (studiedCount / 5).clamp(0.0, 1.0),
      ),
      _MilestoneBadge(
        category: 'Learning',
        title: 'Mastery Builder',
        subtitle: 'Master 10 opposite pairs',
        icon: Icons.verified_rounded,
        color: AppTheme.successColor,
        unlocked: masteredCount >= 10,
        progress: (masteredCount / 10).clamp(0.0, 1.0),
      ),
      _MilestoneBadge(
        category: 'Quizzes',
        title: 'Quiz Starter',
        subtitle: 'Complete 1 quiz',
        icon: Icons.quiz_rounded,
        color: AppTheme.oppositeAccent,
        unlocked: quizzesCompleted >= 1,
        progress: (quizzesCompleted / 1).clamp(0.0, 1.0),
      ),
      _MilestoneBadge(
        category: 'Quizzes',
        title: 'Quiz Champion',
        subtitle: 'Complete 5 quizzes',
        icon: Icons.emoji_events_rounded,
        color: const Color(0xFFD97706),
        unlocked: quizzesCompleted >= 5,
        progress: (quizzesCompleted / 5).clamp(0.0, 1.0),
      ),
      _MilestoneBadge(
        category: 'Streak',
        title: '3-Day Streak',
        subtitle: 'Learn 3 days in a row',
        icon: Icons.local_fire_department_rounded,
        color: AppTheme.highlightAccent,
        unlocked: streakDays >= 3,
        progress: (streakDays / 3).clamp(0.0, 1.0),
      ),
      _MilestoneBadge(
        category: 'Streak',
        title: '7-Day Streak',
        subtitle: 'Learn 7 days in a row',
        icon: Icons.whatshot_rounded,
        color: const Color(0xFFDC2626),
        unlocked: streakDays >= 7,
        progress: (streakDays / 7).clamp(0.0, 1.0),
      ),
    ];

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Leaderboard & Badges'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Daily'),
              Tab(text: 'Weekly'),
              Tab(text: 'Badges'),
            ],
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: Responsive.pagePadding(context),
            child: ResponsiveContainer(
              maxWidth: AppConstants.maxReadingWidth,
              child: TabBarView(
                children: [
                  _RankingList(
                    title: 'Today’s Top Learners',
                    subtitle: 'Rankings update live as you study and take quizzes',
                    entries: dailyEntries,
                    theme: theme,
                    colors: colors,
                  ),
                  _RankingList(
                    title: 'Weekly Champions',
                    subtitle: 'Total learning XP earned this week',
                    entries: weeklyEntries,
                    theme: theme,
                    colors: colors,
                  ),
                  ListView.separated(
                    itemCount: badges.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final badge = badges[index];
                      final tint =
                          badge.unlocked ? badge.color : colors.onSurfaceVariant;
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusLg),
                          side: BorderSide(
                            color: badge.unlocked
                                ? badge.color.withValues(alpha: 0.42)
                                : colors.outlineVariant.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: tint.withValues(
                                    alpha: badge.unlocked ? 0.16 : 0.08,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  badge.unlocked
                                      ? badge.icon
                                      : Icons.lock_outline_rounded,
                                  color: tint,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          badge.title,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: tint.withValues(alpha: 0.12),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            badge.category,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: tint,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      badge.subtitle,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: LinearProgressIndicator(
                                        value: badge.progress,
                                        minHeight: 5,
                                        color: badge.unlocked
                                            ? badge.color
                                            : colors.primary,
                                        backgroundColor:
                                            colors.surfaceContainerHighest,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Icon(
                                badge.unlocked
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: badge.unlocked
                                    ? badge.color
                                    : colors.outlineVariant,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<_LeaderboardEntry> _buildRanking({
    required int userPoints,
    required int userStreak,
    required List<_LeaderboardEntry> peers,
  }) {
    final combined = [
      ...peers,
      _LeaderboardEntry(
        name: 'You',
        points: userPoints,
        streak: userStreak,
        badge: 'OPPORA Learner',
        isCurrentUser: true,
      ),
    ]..sort((a, b) => b.points.compareTo(a.points));
    return combined;
  }
}

class _RankingList extends StatelessWidget {
  const _RankingList({
    required this.title,
    required this.subtitle,
    required this.entries,
    required this.theme,
    required this.colors,
  });

  final String title;
  final String subtitle;
  final List<_LeaderboardEntry> entries;
  final ThemeData theme;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final top3 = entries.take(3).toList();

    return ListView(
      children: [
        Text(title, style: theme.textTheme.titleLarge),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Top 3 podium banner
        if (top3.length == 3) ...[
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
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
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: _PodiumColumn(
                    rank: 2,
                    entry: top3[1],
                    medalColor: const Color(0xFFE2E8F0),
                  ),
                ),
                Expanded(
                  child: _PodiumColumn(
                    rank: 1,
                    entry: top3[0],
                    medalColor: const Color(0xFFFBBF24),
                    isWinner: true,
                  ),
                ),
                Expanded(
                  child: _PodiumColumn(
                    rank: 3,
                    entry: top3[2],
                    medalColor: const Color(0xFFFDBA74),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],

        // Full ranking list
        for (int i = 0; i < entries.length; i++) ...[
          _RankingTile(rank: i + 1, entry: entries[i]),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  const _PodiumColumn({
    required this.rank,
    required this.entry,
    required this.medalColor,
    this.isWinner = false,
  });

  final int rank;
  final _LeaderboardEntry entry;
  final Color medalColor;
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          if (isWinner)
            Icon(Icons.emoji_events_rounded, color: medalColor, size: 28),
          Container(
            width: isWinner ? 56 : 46,
            height: isWinner ? 56 : 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.2),
              border: Border.all(color: medalColor, width: 2.5),
            ),
            child: Text(
              '#$rank',
              style: TextStyle(
                color: medalColor,
                fontWeight: FontWeight.w900,
                fontSize: isWinner ? 18 : 15,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            entry.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
          Text(
            '${entry.points} XP',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _RankingTile extends StatelessWidget {
  const _RankingTile({required this.rank, required this.entry});

  final int rank;
  final _LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final highlight = entry.isCurrentUser;
    final rankColor = switch (rank) {
      1 => const Color(0xFFD97706),
      2 => const Color(0xFF64748B),
      3 => const Color(0xFFB45309),
      _ => colors.primary,
    };

    return Card(
      color: highlight ? colors.primaryContainer.withValues(alpha: 0.45) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        side: BorderSide(
          color: highlight
              ? colors.primary
              : colors.outlineVariant.withValues(alpha: 0.5),
          width: highlight ? 1.6 : 1,
        ),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: rankColor.withValues(alpha: 0.14),
          child: Text(
            '$rank',
            style: TextStyle(
              color: rankColor,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        title: Text(
          entry.name,
          style: TextStyle(
            fontWeight: highlight ? FontWeight.w900 : FontWeight.w700,
          ),
        ),
        subtitle: Text('${entry.badge} • ${entry.streak}d streak'),
        trailing: Text(
          '${entry.points} XP',
          style: theme.textTheme.titleSmall?.copyWith(
            color: highlight ? colors.primary : AppTheme.oppositeAccent,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _LeaderboardEntry {
  const _LeaderboardEntry({
    required this.name,
    required this.points,
    required this.streak,
    required this.badge,
    this.isCurrentUser = false,
  });

  final String name;
  final int points;
  final int streak;
  final String badge;
  final bool isCurrentUser;
}

class _MilestoneBadge {
  const _MilestoneBadge({
    required this.category,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.unlocked,
    required this.progress,
  });

  final String category;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool unlocked;
  final double progress;
}
