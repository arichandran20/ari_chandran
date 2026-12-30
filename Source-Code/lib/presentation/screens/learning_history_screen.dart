import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/oppora_scope.dart';
import '../widgets/word_pair_card.dart';
import 'word_detail_screen.dart';

class LearningHistoryScreen extends StatelessWidget {
  const LearningHistoryScreen({super.key});

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatIsoDate(String? iso) {
    if (iso == null || iso.isEmpty) return 'Not started';
    final parsed = DateTime.tryParse(iso);
    if (parsed == null) return iso;
    return _formatDate(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final controller = OpporaScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final recentPairs = controller.recentPairs;
    final quizHistory = controller.progress.quizHistory;
    final avgPct = controller.averageQuizPercentage;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Learning History'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Studied Words (${recentPairs.length})'),
              Tab(text: 'Quizzes (${quizHistory.length})'),
            ],
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: Responsive.pagePadding(context),
            child: ResponsiveContainer(
              maxWidth: AppConstants.maxReadingWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Summary metrics card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        children: [
                          Expanded(
                            child: _HistoryStat(
                              icon: Icons.menu_book_rounded,
                              label: 'Studied',
                              value: '${controller.progress.studiedIds.length}',
                              color: const Color(0xFF6D28D9),
                            ),
                          ),
                          Expanded(
                            child: _HistoryStat(
                              icon: Icons.quiz_rounded,
                              label: 'Quizzes',
                              value: '${quizHistory.length}',
                              color: AppTheme.oppositeAccent,
                            ),
                          ),
                          Expanded(
                            child: _HistoryStat(
                              icon: Icons.analytics_outlined,
                              label: 'Avg Score',
                              value: quizHistory.isEmpty ? '—' : '$avgPct%',
                              color: AppTheme.successColor,
                            ),
                          ),
                          Expanded(
                            child: _HistoryStat(
                              icon: Icons.calendar_today_rounded,
                              label: 'Last Active',
                              value: controller.progress.lastStudyDateIso == null
                                  ? '—'
                                  : _formatIsoDate(
                                      controller.progress.lastStudyDateIso,
                                    ).split(',').first,
                              color: AppTheme.highlightAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Tab views
                  Expanded(
                    child: TabBarView(
                      children: [
                        // Previously studied words
                        recentPairs.isEmpty
                            ? EmptyStateView(
                                icon: Icons.history_toggle_off_rounded,
                                title: 'No studied words yet',
                                message:
                                    'Open any opposite pair or flip flashcards to start building your study timeline.',
                              )
                            : ListView.separated(
                                itemCount: recentPairs.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: AppSpacing.sm),
                                itemBuilder: (context, index) {
                                  final pair = recentPairs[index];
                                  return WordPairCard(
                                    pair: pair,
                                    isSaved: controller.isSaved(pair.id),
                                    isMastered: controller.isMastered(pair.id),
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => WordDetailScreen(
                                          initialPair: pair,
                                          pairSequence: recentPairs,
                                        ),
                                      ),
                                    ),
                                    onToggleSaved: () =>
                                        controller.toggleSaved(pair.id),
                                  );
                                },
                              ),

                        // Completed quizzes with scores & dates
                        quizHistory.isEmpty
                            ? EmptyStateView(
                                icon: Icons.assignment_outlined,
                                title: 'No completed quizzes yet',
                                message:
                                    'Complete an MCQ quiz or 60-second challenge to track your scores and learning dates here.',
                              )
                            : ListView.separated(
                                itemCount: quizHistory.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: AppSpacing.sm),
                                itemBuilder: (context, index) {
                                  final item = quizHistory[index];
                                  final color = item.percentage >= 80
                                      ? AppTheme.successColor
                                      : item.percentage >= 60
                                          ? AppTheme.oppositeAccent
                                          : AppTheme.highlightAccent;

                                  return Card(
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor:
                                            color.withValues(alpha: 0.14),
                                        child: Text(
                                          '${item.percentage}%',
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: color,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      title: Text(
                                        item.mode.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      subtitle: Text(
                                        '${item.category ?? 'All categories'} • ${_formatDate(item.completedAt)}',
                                        style: TextStyle(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                      trailing: Text(
                                        '${item.score}/${item.total}',
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          color: color,
                                          fontWeight: FontWeight.w900,
                                        ),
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
          ),
        ),
      ),
    );
  }
}

class _HistoryStat extends StatelessWidget {
  const _HistoryStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
