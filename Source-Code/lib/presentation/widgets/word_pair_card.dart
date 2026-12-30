import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/opposite_pair.dart';
import 'motion_widgets.dart';

class WordPairCard extends StatelessWidget {
  const WordPairCard({
    super.key,
    required this.pair,
    required this.isSaved,
    required this.isMastered,
    required this.onTap,
    required this.onToggleSaved,
  });

  final OppositePair pair;
  final bool isSaved;
  final bool isMastered;
  final VoidCallback onTap;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return PressScale(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _MiniTag(
                          label: pair.category,
                          color: colors.primary,
                        ),
                        _MiniTag(
                          label: pair.difficulty.label,
                          color: _difficultyColor(pair.difficulty),
                        ),
                        if (isMastered)
                          const Icon(
                            Icons.verified_rounded,
                            size: 16,
                            color: AppTheme.successColor,
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isSaved ? 'Remove bookmark' : 'Save pair',
                    visualDensity: VisualDensity.compact,
                    onPressed: onToggleSaved,
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Icon(
                        isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        key: ValueKey<bool>(isSaved),
                        color: isSaved
                            ? AppTheme.highlightAccent
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      pair.word,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.swap_horiz_rounded,
                        size: 16,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      pair.opposite,
                      textAlign: TextAlign.end,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppTheme.oppositeAccent,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                pair.wordExample,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }

  Color _difficultyColor(WordDifficulty difficulty) {
    return switch (difficulty) {
      WordDifficulty.beginner => AppTheme.successColor,
      WordDifficulty.intermediate => AppTheme.oppositeAccent,
      WordDifficulty.advanced => AppTheme.highlightAccent,
    };
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
