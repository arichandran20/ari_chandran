import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/services/tts_service.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/opposite_pair.dart';

class FlipFlashcard extends StatelessWidget {
  const FlipFlashcard({
    super.key,
    required this.pair,
    required this.isFlipped,
    required this.isSaved,
    required this.onFlip,
    required this.onToggleSaved,
  });

  final OppositePair pair;
  final bool isFlipped;
  final bool isSaved;
  final VoidCallback onFlip;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onFlip,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: isFlipped ? pi : 0),
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOutCubic,
        builder: (context, angle, _) {
          final showBack = angle > (pi / 2);
          final displayAngle = showBack ? angle - pi : angle;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(displayAngle),
            child: showBack
                ? _FlashcardBack(
                    pair: pair,
                    isSaved: isSaved,
                    onToggleSaved: onToggleSaved,
                  )
                : _FlashcardFront(
                    pair: pair,
                    isSaved: isSaved,
                    onToggleSaved: onToggleSaved,
                  ),
          );
        },
      ),
    );
  }
}

class _FlashcardFront extends StatelessWidget {
  const _FlashcardFront({
    required this.pair,
    required this.isSaved,
    required this.onToggleSaved,
  });

  final OppositePair pair;
  final bool isSaved;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      elevation: 0,
      color: colors.primaryContainer.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        side: BorderSide(color: colors.primary.withValues(alpha: 0.25), width: 1.5),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - AppSpacing.lg * 2)
                    .clamp(0.0, double.infinity),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Chip(
                          label: Text(
                            pair.category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: 'Pronounce ${pair.word} slowly',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => TtsService.instance.speak(
                          pair.word,
                          speedOverride: SpeechSpeed.slow,
                        ),
                        icon: Icon(
                          Icons.slow_motion_video_rounded,
                          color: colors.primary,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Pronounce ${pair.word}',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => TtsService.instance.speak(pair.word),
                        icon: Icon(
                          Icons.volume_up_rounded,
                          color: colors.primary,
                        ),
                      ),
                      IconButton(
                        tooltip: isSaved ? 'Remove bookmark' : 'Save pair',
                        visualDensity: VisualDensity.compact,
                        onPressed: onToggleSaved,
                        icon: Icon(
                          isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: isSaved
                              ? AppTheme.highlightAccent
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: Column(
                      children: [
                        Text(
                          'WHAT IS THE OPPOSITE OF',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          pair.word,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          '${pair.wordPhonetic}  •  ${pair.partOfSpeech}',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: theme.cardColor.withValues(alpha: 0.8),
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                          child: Text(
                            pair.wordDefinition,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.touch_app_rounded,
                        size: 18,
                        color: colors.primary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          'Tap card to reveal opposite',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FlashcardBack extends StatelessWidget {
  const _FlashcardBack({
    required this.pair,
    required this.isSaved,
    required this.onToggleSaved,
  });

  final OppositePair pair;
  final bool isSaved;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      elevation: 0,
      color: AppTheme.oppositeAccent.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        side: BorderSide(
          color: AppTheme.oppositeAccent.withValues(alpha: 0.45),
          width: 1.5,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - AppSpacing.lg * 2)
                    .clamp(0.0, double.infinity),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color:
                                AppTheme.oppositeAccent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Opposite of ${pair.word}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: AppTheme.oppositeAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: 'Pronounce ${pair.opposite} slowly',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => TtsService.instance.speak(
                          pair.opposite,
                          speedOverride: SpeechSpeed.slow,
                        ),
                        icon: const Icon(
                          Icons.slow_motion_video_rounded,
                          color: AppTheme.oppositeAccent,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Pronounce ${pair.opposite}',
                        visualDensity: VisualDensity.compact,
                        onPressed: () =>
                            TtsService.instance.speak(pair.opposite),
                        icon: const Icon(
                          Icons.volume_up_rounded,
                          color: AppTheme.oppositeAccent,
                        ),
                      ),
                      IconButton(
                        tooltip: isSaved ? 'Remove bookmark' : 'Save pair',
                        visualDensity: VisualDensity.compact,
                        onPressed: onToggleSaved,
                        icon: Icon(
                          isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: isSaved
                              ? AppTheme.highlightAccent
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: Column(
                      children: [
                        Text(
                          pair.opposite,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: AppTheme.oppositeAccent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          pair.oppositePhonetic,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          pair.oppositeDefinition,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: theme.cardColor,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Example',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppTheme.oppositeAccent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '“${pair.oppositeExample}”',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Center(
                    child: Text(
                      'Tap to flip back',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
