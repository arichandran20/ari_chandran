import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/services/tts_service.dart';

class PronunciationControlBar extends StatelessWidget {
  const PronunciationControlBar({
    super.key,
    required this.speed,
    required this.isSpeaking,
    required this.onSpeedChanged,
    required this.onListenNormal,
    required this.onListenSlow,
    required this.onStop,
  });

  final SpeechSpeed speed;
  final bool isSpeaking;
  final ValueChanged<SpeechSpeed> onSpeedChanged;
  final VoidCallback onListenNormal;
  final VoidCallback onListenSlow;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      color: colors.primaryContainer.withValues(alpha: 0.32),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.record_voice_over_rounded,
                  size: 18,
                  color: colors.primary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Pronunciation Controls',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                SegmentedButton<SpeechSpeed>(
                  segments: const [
                    ButtonSegment(
                      value: SpeechSpeed.slow,
                      label: Text('Slow'),
                      icon: Icon(Icons.slow_motion_video_rounded, size: 16),
                    ),
                    ButtonSegment(
                      value: SpeechSpeed.normal,
                      label: Text('Normal'),
                      icon: Icon(Icons.speed_rounded, size: 16),
                    ),
                  ],
                  selected: {speed},
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onSelectionChanged: (selection) =>
                      onSpeedChanged(selection.first),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              speed.description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                FilledButton.tonalIcon(
                  onPressed: onListenNormal,
                  icon: Icon(
                    isSpeaking
                        ? Icons.graphic_eq_rounded
                        : Icons.volume_up_rounded,
                    size: 18,
                  ),
                  label: const Text('Listen Pair'),
                ),
                OutlinedButton.icon(
                  onPressed: onListenSlow,
                  icon: const Icon(Icons.slow_motion_video_rounded, size: 18),
                  label: const Text('Slow for Beginners'),
                ),
                if (isSpeaking)
                  TextButton.icon(
                    onPressed: onStop,
                    icon: const Icon(Icons.stop_circle_outlined, size: 18),
                    label: const Text('Stop'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
