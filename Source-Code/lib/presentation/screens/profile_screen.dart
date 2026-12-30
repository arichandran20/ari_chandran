import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/opposite_pair.dart';
import '../widgets/oppora_scope.dart';
import '../widgets/stat_metric_card.dart';
import 'leaderboard_screen.dart';
import 'learning_history_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _username = 'OPPORA Learner';
  int _avatarStyleIndex = 0;

  static const _avatarIcons = <IconData>[
    Icons.school_rounded,
    Icons.auto_stories_rounded,
    Icons.psychology_rounded,
    Icons.emoji_events_rounded,
  ];

  static const _avatarColors = <Color>[
    Color(0xFF6D28D9),
    AppTheme.oppositeAccent,
    AppTheme.highlightAccent,
    Color(0xFF2563EB),
  ];

  void _editUsername() {
    final textController = TextEditingController(text: _username);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Username'),
        content: TextField(
          controller: textController,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Username',
            hintText: 'Enter your name',
            prefixIcon: Icon(Icons.person_outline_rounded),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final next = textController.text.trim();
              if (next.isNotEmpty) {
                setState(() => _username = next);
              }
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ).whenComplete(textController.dispose);
  }

  void _cycleAvatar() {
    setState(() {
      _avatarStyleIndex = (_avatarStyleIndex + 1) % _avatarIcons.length;
    });
  }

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
    final points =
        (masteredCount * 50) + (studiedCount * 10) + (totalQuizCorrect * 15);

    final currentLevel = controller.isLevelUnlocked(WordDifficulty.advanced)
        ? WordDifficulty.advanced
        : controller.isLevelUnlocked(WordDifficulty.intermediate)
            ? WordDifficulty.intermediate
            : WordDifficulty.beginner;

    final avatarColor = _avatarColors[_avatarStyleIndex];
    final avatarIcon = _avatarIcons[_avatarStyleIndex];

    final achievements = <_AchievementBadge>[
      _AchievementBadge(
        title: 'First Step',
        subtitle: 'Study your first word pair',
        icon: Icons.eco_outlined,
        color: AppTheme.successColor,
        unlocked: studiedCount >= 1,
      ),
      _AchievementBadge(
        title: 'Word Collector',
        subtitle: 'Save 3 favourite pairs',
        icon: Icons.bookmark_rounded,
        color: AppTheme.highlightAccent,
        unlocked: controller.progress.savedIds.length >= 3,
      ),
      _AchievementBadge(
        title: 'Quiz Starter',
        subtitle: 'Complete 1 quiz',
        icon: Icons.quiz_rounded,
        color: AppTheme.oppositeAccent,
        unlocked: quizzesCompleted >= 1,
      ),
      _AchievementBadge(
        title: 'Rising Scholar',
        subtitle: 'Master 5 opposite pairs',
        icon: Icons.trending_up_rounded,
        color: const Color(0xFF6D28D9),
        unlocked: masteredCount >= 5,
      ),
      _AchievementBadge(
        title: 'Streak Builder',
        subtitle: 'Reach a 3-day streak',
        icon: Icons.local_fire_department_rounded,
        color: const Color(0xFFEA580C),
        unlocked: streakDays >= 3,
      ),
      _AchievementBadge(
        title: 'Master Mind',
        subtitle: 'Earn 500+ learning points',
        icon: Icons.workspace_premium_rounded,
        color: const Color(0xFFD97706),
        unlocked: points >= 500,
      ),
    ];

    final unlockedCount = achievements.where((a) => a.unlocked).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            tooltip: 'Leaderboard & badges',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const LeaderboardScreen(),
              ),
            ),
            icon: const Icon(Icons.emoji_events_outlined),
          ),
          IconButton(
            tooltip: 'Learning history',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const LearningHistoryScreen(),
              ),
            ),
            icon: const Icon(Icons.history_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: Responsive.pagePadding(context),
          children: [
            ResponsiveContainer(
              maxWidth: AppConstants.maxReadingWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Profile hero card
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xl),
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
                          color:
                              const Color(0xFF5B21B6).withValues(alpha: 0.24),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            GestureDetector(
                              onTap: _cycleAvatar,
                              child: Container(
                                width: 88,
                                height: 88,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.7),
                                    width: 3,
                                  ),
                                ),
                                child: CircleAvatar(
                                  backgroundColor:
                                      avatarColor.withValues(alpha: 0.14),
                                  child: Icon(
                                    avatarIcon,
                                    size: 40,
                                    color: avatarColor,
                                  ),
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: _cycleAvatar,
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.palette_outlined,
                                  size: 16,
                                  color: Color(0xFF5B21B6),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                _username,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Edit username',
                              onPressed: _editUsername,
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: Colors.white70,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.workspace_premium_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${currentLevel.label} Level',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _HeroMiniPill(
                              icon: Icons.stars_rounded,
                              label: '$points pts',
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            _HeroMiniPill(
                              icon: Icons.local_fire_department_rounded,
                              label: '$streakDays day streak',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Learning Stats Grid
                  Text(
                    'Learning Overview',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: StatMetricCard(
                          label: 'Words Learned',
                          value: '$studiedCount',
                          icon: Icons.menu_book_rounded,
                          accentColor: const Color(0xFF6D28D9),
                          caption: '$masteredCount mastered',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: StatMetricCard(
                          label: 'Quizzes Done',
                          value: '$quizzesCompleted',
                          icon: Icons.quiz_rounded,
                          accentColor: AppTheme.oppositeAccent,
                          caption: quizzesCompleted == 0
                              ? 'Take your first'
                              : '${controller.averageQuizPercentage}% avg',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: StatMetricCard(
                          label: 'Total Points',
                          value: '$points',
                          icon: Icons.stars_rounded,
                          accentColor: const Color(0xFFD97706),
                          caption: 'XP earned',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: StatMetricCard(
                          label: 'Learning Streak',
                          value: '${streakDays}d',
                          icon: Icons.local_fire_department_rounded,
                          accentColor: AppTheme.highlightAccent,
                          caption: streakDays > 0 ? 'Keep it up!' : 'Start today',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Achievements Grid
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Achievements',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      Text(
                        '$unlockedCount / ${achievements.length} unlocked',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: achievements.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: AppSpacing.sm,
                      mainAxisSpacing: AppSpacing.sm,
                      childAspectRatio: 1.48,
                    ),
                    itemBuilder: (context, index) {
                      final item = achievements[index];
                      final tint =
                          item.unlocked ? item.color : colors.onSurfaceVariant;
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusLg),
                          side: BorderSide(
                            color: item.unlocked
                                ? item.color.withValues(alpha: 0.4)
                                : colors.outlineVariant.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(7),
                                    decoration: BoxDecoration(
                                      color: tint.withValues(
                                        alpha: item.unlocked ? 0.15 : 0.08,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      item.unlocked
                                          ? item.icon
                                          : Icons.lock_outline_rounded,
                                      size: 18,
                                      color: tint,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (item.unlocked)
                                    Icon(
                                      Icons.check_circle_rounded,
                                      size: 16,
                                      color: item.color,
                                    ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: item.unlocked
                                          ? colors.onSurface
                                          : colors.onSurfaceVariant,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    item.subtitle,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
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
          ],
        ),
      ),
    );
  }
}

class _HeroMiniPill extends StatelessWidget {
  const _HeroMiniPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _AchievementBadge {
  const _AchievementBadge({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.unlocked,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool unlocked;
}
