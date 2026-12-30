import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/quiz_question.dart';

class QuizResultScreen extends StatelessWidget {
  const QuizResultScreen({
    super.key,
    required this.records,
    required this.modeTitle,
    required this.onRetry,
    this.categoryLabel,
    this.onChangeSettings,
    this.embedded = false,
  });

  final List<QuizAnswerRecord> records;
  final String modeTitle;
  final String? categoryLabel;
  final VoidCallback onRetry;
  final VoidCallback? onChangeSettings;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final total = records.length;
    final correct = records.where((r) => r.isCorrect).length;
    final incorrect = total - correct;
    final pct = total == 0 ? 0 : ((correct / total) * 100).round();

    final (String levelLabel, Color levelColor, IconData levelIcon) =
        switch (pct) {
      >= 90 => (
          'Mastery Level',
          AppTheme.successColor,
          Icons.workspace_premium_rounded,
        ),
      >= 75 => (
          'Great Performance',
          AppTheme.oppositeAccent,
          Icons.emoji_events_rounded,
        ),
      >= 50 => (
          'Good Progress',
          const Color(0xFF6D28D9),
          Icons.trending_up_rounded,
        ),
      _ => (
          'Keep Practicing',
          AppTheme.highlightAccent,
          Icons.auto_stories_rounded,
        ),
    };

    final content = ListView(
      padding: embedded ? EdgeInsets.zero : Responsive.pagePadding(context),
      children: [
        ResponsiveContainer(
          maxWidth: AppConstants.maxReadingWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
                  // Hero card with progress chart
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: levelColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(levelIcon, size: 16, color: levelColor),
                                const SizedBox(width: 6),
                                Text(
                                  levelLabel,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: levelColor,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '$modeTitle${categoryLabel != null ? " • $categoryLabel" : ""}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Progress donut chart
                          SizedBox(
                            width: 176,
                            height: 176,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween<double>(
                                begin: 0,
                                end: total == 0 ? 0 : correct / total,
                              ),
                              duration: const Duration(milliseconds: 900),
                              curve: Curves.easeOutCubic,
                              builder: (context, progress, _) {
                                return CustomPaint(
                                  painter: _ResultDonutPainter(
                                    correctFraction: progress,
                                    correctColor: AppTheme.successColor,
                                    incorrectColor: colors.error,
                                    trackColor: colors.surfaceContainerHighest,
                                    hasData: total > 0,
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '${(progress * 100).round()}%',
                                          style: theme.textTheme.displaySmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w900,
                                            color: levelColor,
                                          ),
                                        ),
                                        Text(
                                          'Accuracy',
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Chart legend
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _LegendDot(
                                label: 'Correct ($correct)',
                                color: AppTheme.successColor,
                              ),
                              const SizedBox(width: AppSpacing.lg),
                              _LegendDot(
                                label: 'Incorrect ($incorrect)',
                                color: colors.error,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // 4 Stat summary tiles
                  Row(
                    children: [
                      Expanded(
                        child: _ResultStatCard(
                          label: 'Total',
                          value: '$total',
                          color: const Color(0xFF6D28D9),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: _ResultStatCard(
                          label: 'Correct',
                          value: '$correct',
                          color: AppTheme.successColor,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: _ResultStatCard(
                          label: 'Incorrect',
                          value: '$incorrect',
                          color: colors.error,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: _ResultStatCard(
                          label: 'Score',
                          value: '$pct%',
                          color: AppTheme.oppositeAccent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Action buttons
                  Row(
                    children: [
                      if (onChangeSettings != null) ...[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: onChangeSettings,
                            icon: const Icon(Icons.tune_rounded),
                            label: const Text('Settings'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: onRetry,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF6D28D9),
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.replay_rounded),
                          label: const Text('Retry Quiz'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Detailed answer review
                  Text(
                    'Answer Review',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final record in records) ...[
                    Card(
                      child: ListTile(
                        leading: Icon(
                          record.isCorrect
                              ? Icons.check_circle_rounded
                              : Icons.cancel_rounded,
                          color: record.isCorrect
                              ? AppTheme.successColor
                              : colors.error,
                        ),
                        title: Text(
                          '${record.question.pair.word} ↔ ${record.question.pair.opposite}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          record.isCorrect
                              ? 'Your answer: ${record.selectedAnswer}'
                              : 'You picked: ${record.selectedAnswer} • Correct: ${record.question.correctAnswer}',
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                ],
              ),
            ),
          ],
        );
    if (embedded) return content;
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz Results')),
      body: SafeArea(child: content),
    );
  }
}

class _ResultStatCard extends StatelessWidget {
  const _ResultStatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        child: Column(
          children: [
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 10, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}

class _ResultDonutPainter extends CustomPainter {
  const _ResultDonutPainter({
    required this.correctFraction,
    required this.correctColor,
    required this.incorrectColor,
    required this.trackColor,
    required this.hasData,
  });

  final double correctFraction;
  final Color correctColor;
  final Color incorrectColor;
  final Color trackColor;
  final bool hasData;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 18.0;
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = hasData ? incorrectColor.withValues(alpha: 0.25) : trackColor;

    canvas.drawArc(rect, 0, 2 * math.pi, false, trackPaint);

    if (!hasData || correctFraction <= 0) return;

    final correctPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = correctColor;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * correctFraction.clamp(0.0, 1.0),
      false,
      correctPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ResultDonutPainter oldDelegate) =>
      oldDelegate.correctFraction != correctFraction;
}
