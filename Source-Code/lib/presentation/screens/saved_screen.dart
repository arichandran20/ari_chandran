import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/opposite_pair.dart';
import '../controllers/oppora_controller.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/oppora_scope.dart';
import '../widgets/word_pair_card.dart';
import 'admin_dashboard_screen.dart';
import 'learning_history_screen.dart';
import 'offline_sync_screen.dart';
import 'word_detail_screen.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = OpporaScope.of(context);
    final theme = Theme.of(context);
    final savedPairs = controller.savedPairs;
    final masteredPairs = controller.masteredPairs;
    final quizHistory = controller.progress.quizHistory;

    return DefaultTabController(
      length: 3,
      child: SafeArea(
        child: Padding(
          padding: Responsive.pagePadding(context),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Library', style: theme.textTheme.headlineMedium),
                          Text(
                            'Revisit saved items and track your progress',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Learning history',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const LearningHistoryScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.history_rounded),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    IconButton.filledTonal(
                      tooltip: 'Settings',
                      onPressed: () => _showSettingsSheet(context),
                      icon: const Icon(Icons.settings_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TabBar(
                  tabs: [
                    Tab(text: 'Saved (${savedPairs.length})'),
                    Tab(text: 'Mastered (${masteredPairs.length})'),
                    Tab(text: 'Quizzes (${quizHistory.length})'),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: TabBarView(
                    children: [
                      // Saved tab (with search, category filter, remove & revision)
                      _SavedWordsTab(
                        savedPairs: savedPairs,
                        onOpenDetail: (pair, sequence) =>
                            _openDetail(context, pair, sequence),
                      ),

                      // Mastered tab
                      masteredPairs.isEmpty
                          ? EmptyStateView(
                              icon: Icons.verified_outlined,
                              title: 'Start mastering opposites',
                              message:
                                  'Mark pairs as mastered from Flashcards or Word Detail pages to build your confidence log.',
                              actionLabel: 'Open flashcards',
                              onAction: () => controller.setTabIndex(2),
                            )
                          : _PairListView(
                              pairs: masteredPairs,
                              onTapPair: (pair) =>
                                  _openDetail(context, pair, masteredPairs),
                            ),

                      // Quiz history tab
                      quizHistory.isEmpty
                          ? EmptyStateView(
                              icon: Icons.quiz_outlined,
                              title: 'No quiz results yet',
                              message:
                                  'Complete a quick quiz to see your accuracy and track improvement over time.',
                              actionLabel: 'Take a quiz',
                              onAction: () => controller.setTabIndex(3),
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
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${item.category ?? 'All categories'} • ${_formatDate(item.completedAt)}',
                                    ),
                                    trailing: Text(
                                      '${item.score}/${item.total}',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                        color: color,
                                        fontWeight: FontWeight.w800,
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

  void _showSettingsSheet(BuildContext context) {
    final controller = OpporaScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return ListenableBuilder(
          listenable: controller,
          builder: (_, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xs,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Appearance',
                    style: Theme.of(sheetContext).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_rounded),
                        label: Text('System'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_rounded),
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_rounded),
                        label: Text('Dark'),
                      ),
                    ],
                    selected: {controller.themeMode},
                    onSelectionChanged: (selection) {
                      controller.setThemeMode(selection.first);
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Divider(),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Daily Vocabulary Reminder',
                    style: Theme.of(sheetContext).textTheme.titleMedium,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: Icon(
                      controller.reminderSettings.enabled
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_off_outlined,
                      color: controller.reminderSettings.enabled
                          ? const Color(0xFF6D28D9)
                          : Theme.of(sheetContext).colorScheme.onSurfaceVariant,
                    ),
                    title: const Text(
                      'Enable daily reminder',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      controller.reminderSettings.enabled
                          ? 'Scheduled every day at ${controller.reminderSettings.formattedTime}'
                          : 'Get a friendly nudge to learn a new opposite pair',
                    ),
                    value: controller.reminderSettings.enabled,
                    onChanged: (enabled) async {
                      await controller.setReminderEnabled(enabled);
                      if (sheetContext.mounted) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                enabled
                                    ? 'Daily reminder set for ${controller.reminderSettings.formattedTime}'
                                    : 'Daily reminders turned off',
                              ),
                            ),
                          );
                      }
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    enabled: controller.reminderSettings.enabled,
                    leading: const Icon(Icons.schedule_rounded),
                    title: const Text(
                      'Reminder time',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(controller.reminderSettings.formattedTime),
                    trailing: TextButton(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: sheetContext,
                          initialTime: TimeOfDay(
                            hour: controller.reminderSettings.hour,
                            minute: controller.reminderSettings.minute,
                          ),
                        );
                        if (picked == null) return;
                        await controller.setReminderTime(
                          picked.hour,
                          picked.minute,
                        );
                        if (sheetContext.mounted) {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Daily reminder updated to ${controller.reminderSettings.formattedTime}',
                                ),
                              ),
                            );
                        }
                      },
                      child: const Text('Change'),
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.offline_pin_outlined,
                      color: AppTheme.oppositeAccent,
                    ),
                    title: const Text(
                      'Offline access & sync',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'View cached words, bookmarks, history & sync status.',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const OfflineSyncScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.admin_panel_settings_outlined,
                      color: Color(0xFF6D28D9),
                    ),
                    title: const Text(
                      'Admin dashboard',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Manage words, categories, quiz questions & statistics.',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AdminDashboardScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.delete_outline_rounded,
                      color: Theme.of(sheetContext).colorScheme.error,
                    ),
                    title: Text(
                      'Reset learning progress',
                      style: TextStyle(
                        color: Theme.of(sheetContext).colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: const Text(
                      'Clears saved pairs, mastered status, streak, and quiz history.',
                    ),
                    onTap: () async {
                      final confirmed = await showDialog<bool>(
                        context: sheetContext,
                        builder: (dialogContext) => AlertDialog(
                          title: const Text('Reset progress?'),
                          content: const Text(
                            'This will remove all saved words, mastered pairs, and quiz history.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.of(dialogContext).pop(false),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              onPressed: () =>
                                  Navigator.of(dialogContext).pop(true),
                              child: const Text('Reset'),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true) {
                        await controller.resetProgress();
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _SavedWordsTab extends StatefulWidget {
  const _SavedWordsTab({
    required this.savedPairs,
    required this.onOpenDetail,
  });

  final List<OppositePair> savedPairs;
  final void Function(OppositePair pair, List<OppositePair> sequence)
      onOpenDetail;

  @override
  State<_SavedWordsTab> createState() => _SavedWordsTabState();
}

class _SavedWordsTabState extends State<_SavedWordsTab> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = OpporaScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (widget.savedPairs.isEmpty) {
      return EmptyStateView(
        icon: Icons.bookmark_border_rounded,
        title: 'No saved word pairs yet',
        message:
            'Tap the bookmark icon on any opposite pair to save it for quick revision.',
        actionLabel: 'Browse words',
        onAction: () => controller.setTabIndex(1),
      );
    }

    final categories = widget.savedPairs
        .map((p) => p.category)
        .toSet()
        .toList()
      ..sort();

    final filtered = widget.savedPairs.where((pair) {
      final matchesCat =
          _selectedCategory == null || pair.category == _selectedCategory;
      return matchesCat && pair.matchesQuery(_query);
    }).toList();

    final columns = Responsive.gridColumns(context, max: 3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Search saved words
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search your saved pairs…',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                    icon: const Icon(Icons.close_rounded),
                  )
                : null,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),

        // Category filter chips
        if (categories.length > 1) ...[
          CategoryChipBar(
            categories: categories,
            selectedCategory: _selectedCategory,
            onSelected: (cat) => setState(() => _selectedCategory = cat),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],

        // Revision bar
        Row(
          children: [
            Text(
              '${filtered.length} saved ${filtered.length == 1 ? 'pair' : 'pairs'}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            if (filtered.isNotEmpty)
              FilledButton.tonalIcon(
                onPressed: () =>
                    widget.onOpenDetail(filtered.first, filtered),
                icon: const Icon(Icons.auto_stories_rounded, size: 18),
                label: const Text('Start Revision'),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),

        // Saved list / grid
        Expanded(
          child: filtered.isEmpty
              ? EmptyStateView(
                  icon: Icons.filter_list_off_rounded,
                  title: 'No matches in saved pairs',
                  message:
                      'Try clearing your search or choosing another category filter.',
                  actionLabel: 'Clear filters',
                  onAction: () {
                    _searchController.clear();
                    setState(() {
                      _query = '';
                      _selectedCategory = null;
                    });
                  },
                )
              : columns == 1
                  ? ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, index) => _buildSavedCard(
                        context,
                        controller,
                        filtered[index],
                        filtered,
                      ),
                    )
                  : GridView.builder(
                      itemCount: filtered.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: AppSpacing.sm,
                        mainAxisSpacing: AppSpacing.sm,
                        mainAxisExtent: 176,
                      ),
                      itemBuilder: (context, index) => _buildSavedCard(
                        context,
                        controller,
                        filtered[index],
                        filtered,
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildSavedCard(
    BuildContext context,
    OpporaController controller,
    OppositePair pair,
    List<OppositePair> sequence,
  ) {
    return WordPairCard(
      pair: pair,
      isSaved: true,
      isMastered: controller.isMastered(pair.id),
      onTap: () => widget.onOpenDetail(pair, sequence),
      onToggleSaved: () {
        controller.toggleSaved(pair.id);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Removed "${pair.word} ↔ ${pair.opposite}"'),
              action: SnackBarAction(
                label: 'Undo',
                onPressed: () => controller.toggleSaved(pair.id),
              ),
            ),
          );
      },
    );
  }
}

class _PairListView extends StatelessWidget {
  const _PairListView({required this.pairs, required this.onTapPair});

  final List<OppositePair> pairs;
  final ValueChanged<OppositePair> onTapPair;

  @override
  Widget build(BuildContext context) {
    final controller = OpporaScope.of(context);
    final columns = Responsive.gridColumns(context, max: 3);

    if (columns == 1) {
      return ListView.separated(
        itemCount: pairs.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          final pair = pairs[index];
          return WordPairCard(
            pair: pair,
            isSaved: controller.isSaved(pair.id),
            isMastered: controller.isMastered(pair.id),
            onTap: () => onTapPair(pair),
            onToggleSaved: () => controller.toggleSaved(pair.id),
          );
        },
      );
    }

    return GridView.builder(
      itemCount: pairs.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
        mainAxisExtent: 176,
      ),
      itemBuilder: (context, index) {
        final pair = pairs[index];
        return WordPairCard(
          pair: pair,
          isSaved: controller.isSaved(pair.id),
          isMastered: controller.isMastered(pair.id),
          onTap: () => onTapPair(pair),
          onToggleSaved: () => controller.toggleSaved(pair.id),
        );
      },
    );
  }
}
