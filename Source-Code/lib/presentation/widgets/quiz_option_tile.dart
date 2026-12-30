import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_theme.dart';

enum QuizOptionState { idle, selectedCorrect, selectedWrong, revealedCorrect, dimmed }

class QuizOptionTile extends StatelessWidget {
  const QuizOptionTile({
    super.key,
    required this.label,
    required this.indexLabel,
    required this.state,
    required this.onTap,
  });

  final String label;
  final String indexLabel;
  final QuizOptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final (Color bg, Color border, Color textColor, IconData? trailing) =
        switch (state) {
      QuizOptionState.idle => (
          theme.cardColor,
          colors.outlineVariant,
          colors.onSurface,
          null,
        ),
      QuizOptionState.selectedCorrect => (
          AppTheme.successColor.withValues(alpha: 0.14),
          AppTheme.successColor,
          AppTheme.successColor,
          Icons.check_circle_rounded,
        ),
      QuizOptionState.revealedCorrect => (
          AppTheme.successColor.withValues(alpha: 0.1),
          AppTheme.successColor,
          AppTheme.successColor,
          Icons.check_circle_outline_rounded,
        ),
      QuizOptionState.selectedWrong => (
          colors.error.withValues(alpha: 0.12),
          colors.error,
          colors.error,
          Icons.cancel_rounded,
        ),
      QuizOptionState.dimmed => (
          theme.cardColor.withValues(alpha: 0.55),
          colors.outlineVariant.withValues(alpha: 0.4),
          colors.onSurfaceVariant,
          null,
        ),
    };

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm + 4,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(
              color: border,
              width: state == QuizOptionState.idle || state == QuizOptionState.dimmed
                  ? 1
                  : 1.8,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: state == QuizOptionState.idle
                      ? colors.surfaceContainerHighest
                      : border.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  indexLabel,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: state == QuizOptionState.idle ? colors.onSurfaceVariant : textColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (trailing != null) Icon(trailing, color: textColor, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
