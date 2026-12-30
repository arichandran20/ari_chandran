import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/quiz_question.dart';
import '../widgets/oppora_scope.dart';

class SpeedChallengeScreen extends StatefulWidget {
  const SpeedChallengeScreen({super.key});

  @override
  State<SpeedChallengeScreen> createState() => _SpeedChallengeScreenState();
}

class _SpeedChallengeScreenState extends State<SpeedChallengeScreen> {
  static const int _durationSeconds = 60;

  Timer? _timer;
  List<QuizQuestion> _queue = const [];
  final List<QuizAnswerRecord> _history = [];

  int _timeLeft = _durationSeconds;
  int _qIndex = 0;
  int _score = 0;
  int _streak = 0;
  int _bestStreak = 0;
  bool _started = false;
  bool _finished = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startChallenge() {
    final controller = OpporaScope.of(context);
    final matchQs = controller.generateQuiz(
      mode: QuizMode.matchOpposite,
      questionCount: 25,
    );
    final contextQs = controller.generateQuiz(
      mode: QuizMode.contextFill,
      questionCount: 15,
    );
    final combined = [...matchQs, ...contextQs]..shuffle();

    _timer?.cancel();
    setState(() {
      _queue = combined;
      _history.clear();
      _timeLeft = _durationSeconds;
      _qIndex = 0;
      _score = 0;
      _streak = 0;
      _bestStreak = 0;
      _started = true;
      _finished = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_timeLeft <= 1) {
        timer.cancel();
        _finishChallenge();
      } else {
        setState(() => _timeLeft -= 1);
      }
    });
  }

  void _finishChallenge() {
    final correct = _history.where((r) => r.isCorrect).length;
    if (_history.isNotEmpty) {
      OpporaScope.of(context).recordQuizResult(
        QuizResult(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          mode: QuizMode.matchOpposite,
          score: correct,
          total: _history.length,
          completedAt: DateTime.now(),
          category: '60s Challenge',
        ),
      );
    }
    SystemSound.play(SystemSoundType.alert);
    setState(() {
      _timeLeft = 0;
      _finished = true;
    });
  }

  void _answer(String selected) {
    if (_finished || _queue.isEmpty) return;
    final question = _queue[_qIndex % _queue.length];
    final record = QuizAnswerRecord(
      question: question,
      selectedAnswer: selected,
    );

    if (record.isCorrect) {
      SystemSound.play(SystemSoundType.click);
      HapticFeedback.lightImpact();
      OpporaScope.of(context).markStudied(question.pair.id);
      _streak += 1;
      if (_streak > _bestStreak) _bestStreak = _streak;
      _score += 10 + (_streak >= 3 ? 5 : 0);
    } else {
      HapticFeedback.heavyImpact();
      _streak = 0;
    }

    setState(() {
      _history.add(record);
      _qIndex += 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('60-Second Challenge'),
      ),
      body: SafeArea(
        child: Padding(
          padding: Responsive.pagePadding(context),
          child: ResponsiveContainer(
            maxWidth: AppConstants.maxReadingWidth,
            child: !_started
                ? _buildIntro(context, theme, colors)
                : _finished
                    ? _buildReport(context, theme, colors)
                    : _buildActive(context, theme, colors),
          ),
        ),
      ),
    );
  }

  Widget _buildIntro(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
  ) {
    return Center(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF5B21B6), AppTheme.oppositeAccent],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.timer_rounded,
                  size: 46,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                '60-Second Vocabulary Sprint',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Answer as many random opposite-word questions as you can in one minute. Earn streak bonuses and get a full performance report!',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: _startChallenge,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF6D28D9),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(200, 52),
                ),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text(
                  'Start 60s Challenge',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActive(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
  ) {
    final question = _queue[_qIndex % _queue.length];
    final timerColor = _timeLeft > 30
        ? AppTheme.successColor
        : _timeLeft > 12
            ? AppTheme.warningColor
            : colors.error;

    return ListView(
      children: [
        // Animated countdown ring + Score + Streak
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                AnimatedScale(
                  scale: _timeLeft <= 10 && _timeLeft.isEven ? 1.08 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: _timeLeft / _durationSeconds,
                          strokeWidth: 6,
                          color: timerColor,
                          backgroundColor: colors.surfaceContainerHighest,
                        ),
                        Text(
                          '$_timeLeft',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: timerColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Score: $_score',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: const Color(0xFF6D28D9),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Answered: ${_history.length} • Streak: $_streak',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_streak >= 3)
                  Chip(
                    avatar: const Icon(
                      Icons.local_fire_department_rounded,
                      size: 16,
                      color: AppTheme.highlightAccent,
                    ),
                    label: const Text('+5'),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Question card
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: Card(
            key: ValueKey(_qIndex),
            color: colors.primaryContainer.withValues(alpha: 0.42),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    question.mode == QuizMode.matchOpposite
                        ? 'PICK THE OPPOSITE'
                        : 'COMPLETE THE SENTENCE',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: const Color(0xFF6D28D9),
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    question.prompt,
                    style: question.mode == QuizMode.matchOpposite
                        ? theme.textTheme.displaySmall?.copyWith(
                            color: const Color(0xFF6D28D9),
                            fontWeight: FontWeight.w900,
                          )
                        : theme.textTheme.titleLarge?.copyWith(height: 1.35),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Quick-tap answer buttons
        for (final option in question.options) ...[
          FilledButton.tonal(
            onPressed: () => _answer(option),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
            ),
            child: Text(
              option,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }

  Widget _buildReport(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
  ) {
    final total = _history.length;
    final correct = _history.where((r) => r.isCorrect).length;
    final accuracy = total == 0 ? 0 : ((correct / total) * 100).round();
    final rank = _score >= 120
        ? 'Lightning Scholar'
        : _score >= 60
            ? 'Speed Master'
            : 'Quick Learner';

    return ListView(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  size: 48,
                  color: AppTheme.warningColor,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Performance Report',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  rank,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: const Color(0xFF6D28D9),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  '$_score pts',
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: const Color(0xFF6D28D9),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _ReportMetric(label: 'Answered', value: '$total'),
                    ),
                    Expanded(
                      child: _ReportMetric(label: 'Correct', value: '$correct'),
                    ),
                    Expanded(
                      child:
                          _ReportMetric(label: 'Accuracy', value: '$accuracy%'),
                    ),
                    Expanded(
                      child: _ReportMetric(
                        label: 'Best Streak',
                        value: '$_bestStreak',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: _startChallenge,
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Run Another 60s'),
                ),
              ],
            ),
          ),
        ),
        if (_history.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text('Question Breakdown', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          for (final rec in _history) ...[
            Card(
              child: ListTile(
                dense: true,
                leading: Icon(
                  rec.isCorrect
                      ? Icons.check_circle_rounded
                      : Icons.cancel_rounded,
                  color: rec.isCorrect ? AppTheme.successColor : colors.error,
                ),
                title: Text(
                  '${rec.question.pair.word} ↔ ${rec.question.pair.opposite}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  rec.isCorrect
                      ? 'Answered: ${rec.selectedAnswer}'
                      : 'You picked: ${rec.selectedAnswer} • Correct: ${rec.question.correctAnswer}',
                ),
              ),
            ),
            const SizedBox(height: 6),
          ],
        ],
      ],
    );
  }
}

class _ReportMetric extends StatelessWidget {
  const _ReportMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
