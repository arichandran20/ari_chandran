import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../data/datasources/offline_hive_store.dart';
import '../widgets/oppora_scope.dart';

class OfflineSyncScreen extends StatefulWidget {
  const OfflineSyncScreen({super.key});

  @override
  State<OfflineSyncScreen> createState() => _OfflineSyncScreenState();
}

class _OfflineSyncScreenState extends State<OfflineSyncScreen> {
  bool _isOnline = true;
  bool _isSyncing = false;
  DateTime? _lastSyncedAt;

  @override
  void initState() {
    super.initState();
    _lastSyncedAt = OfflineHiveStore.instance.lastSyncedAt;
  }

  Future<void> _runSync() async {
    if (_isSyncing) return;
    final controller = OpporaScope.of(context);

    if (!_isOnline) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'You are offline. Changes stay safely queued in Hive until connected.',
            ),
          ),
        );
      return;
    }

    setState(() => _isSyncing = true);
    final result = await OfflineHiveStore.instance.syncNow(
      allPairs: controller.allPairs,
      progress: controller.progress,
      isOnline: _isOnline,
    );
    if (!mounted) return;
    setState(() {
      _isSyncing = false;
      _lastSyncedAt = result.lastSyncedAt;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Synced ${result.downloadedWordsCount} words, bookmarks, history & quizzes.',
          ),
        ),
      );
  }

  String _formatSyncTime(DateTime? dt) {
    if (dt == null) return 'Not synced yet';
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return 'Today at $hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final controller = OpporaScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final snap = OfflineHiveStore.instance.snapshot(
      allPairs: controller.allPairs,
      progress: controller.progress,
      isOnline: _isOnline,
      isSyncing: _isSyncing,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline Access & Sync'),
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
                  // Status Hero Card
                  Card(
                    color: (_isOnline
                            ? AppTheme.successColor
                            : AppTheme.warningColor)
                        .withValues(alpha: 0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      side: BorderSide(
                        color: (_isOnline
                                ? AppTheme.successColor
                                : AppTheme.warningColor)
                            .withValues(alpha: 0.35),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _isOnline
                                    ? Icons.cloud_done_rounded
                                    : Icons.cloud_off_rounded,
                                color: _isOnline
                                    ? AppTheme.successColor
                                    : AppTheme.warningColor,
                                size: 28,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _isOnline
                                          ? 'Connected • Auto-Sync Ready'
                                          : 'Offline Mode Active',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      'Last synced: ${_formatSyncTime(_lastSyncedAt)}',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'Simulate internet connection',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              _isOnline
                                  ? 'Toggle off to test offline access'
                                  : 'OPPORA is serving all data from Hive cache',
                            ),
                            value: _isOnline,
                            onChanged: (value) {
                              setState(() => _isOnline = value);
                              if (value && snap.pendingChangesCount > 0) {
                                _runSync();
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Cached Offline Data Summary
                  Text(
                    'Stored Locally in Hive',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _CacheItemTile(
                    icon: Icons.menu_book_rounded,
                    color: const Color(0xFF6D28D9),
                    title: 'Downloaded Words',
                    subtitle: 'All opposite pairs with examples & tips',
                    trailing: '${snap.downloadedWordsCount} pairs',
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _CacheItemTile(
                    icon: Icons.bookmark_rounded,
                    color: AppTheme.highlightAccent,
                    title: 'Bookmarks / Saved Pairs',
                    subtitle: 'Available instantly without internet',
                    trailing: '${snap.bookmarksCount} saved',
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _CacheItemTile(
                    icon: Icons.history_rounded,
                    color: AppTheme.oppositeAccent,
                    title: 'Learning History',
                    subtitle: 'Studied words, mastery & daily streak',
                    trailing: '${snap.historyCount} words',
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _CacheItemTile(
                    icon: Icons.quiz_rounded,
                    color: AppTheme.successColor,
                    title: 'Quizzes & Scores',
                    subtitle: 'Full MCQ & challenge history cached',
                    trailing: '${snap.quizzesCount} quizzes',
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Pending queue info & Sync Now button
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        children: [
                          Icon(
                            snap.pendingChangesCount > 0
                                ? Icons.sync_problem_rounded
                                : Icons.check_circle_outline_rounded,
                            color: snap.pendingChangesCount > 0
                                ? AppTheme.warningColor
                                : AppTheme.successColor,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              snap.pendingChangesCount > 0
                                  ? '${snap.pendingChangesCount} offline change(s) queued to sync'
                                  : 'All local changes are up to date',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton.icon(
                    onPressed: _isSyncing ? null : _runSync,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF6D28D9),
                      foregroundColor: Colors.white,
                    ),
                    icon: _isSyncing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.sync_rounded),
                    label: Text(_isSyncing ? 'Synchronizing…' : 'Sync Now'),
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

class _CacheItemTile extends StatelessWidget {
  const _CacheItemTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(subtitle),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            trailing,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
