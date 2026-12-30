import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/opposite_pair.dart';
import '../widgets/oppora_scope.dart';

class TrueFalseScreen extends StatefulWidget {
  const TrueFalseScreen({super.key});

  @override
  State<TrueFalseScreen> createState() => _TrueFalseScreenState();
}

class _TrueFalseScreenState extends State<TrueFalseScreen> {
  static const int _roundSize = 6;

  final Random _random = Random();
  List<_TrueFalseQuestion> _questions = const [];
  final List<bool> _results = [];

  int _index = 0;
  bool? _selectedAnswer;
  bool _finished = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _startNewRound();
    }
  }

  void _startNewRound() {
    final allPairs = OpporaScope.of(context).allPairs;
    final shuffled = List<OppositePair>.from(allPairs)..shuffle(_random);
    final selected = shuffled.take(_roundSize).toList();
    final questions = <_TrueFalseQuestion>[];

    for (final pair in selected) {
      final isTrue = _random.nextBool();
      if (isTrue) {
        questions.add(
          _TrueFalseQuestion(
            pair: pair,
            firstWord: pair.word,
            secondWord: pair.opposite,
            isOpposite: true,
            explanation:
                'Yes! "${pair.word}" and "${pair.opposite}" are opposites. ${pair.usageTip}',
          ),
        );
      } else {
        final others = allPairs.where((p) => p.id != pair.id).toList();
        final decoyPair = others[_random.nextInt(others.length)];
        final decoyWord =
            _random.nextBool() ? decoyPair.word : decoyPair.opposite;
        questions.add(
          _TrueFalseQuestion(
            pair: pair,
            firstWord: pair.word,
            secondWord: decoyWord,
            isOpposite: false,
            explanation:
                'No — the true opposite of "${pair.word}" is "${pair.opposite}", '
                'whereas "$decoyWord" is the opposite of "${decoyWord == decoyPair.word ? decoyPair.opposite : decoyPair.word}".',
          ),
        );
      }
    }

    setState(() {
      _questions = questions;
      _results.clear();
      _index = 0;
      _selectedAnswer = null;
      _finished = false;
    });
  }

  void _answer(bool guess) {
    if (_selectedAnswer != null) return;
    final q = _questions[_index];
    final correct = guess == q.isOpposite;
    if (correct) {
      SystemSound.play(SystemSoundType.click);
      HapticFeedback.lightImpact();
      OpporaScope.of(context).setMastered(q.pair.id, true);
    } else {
      SystemSound.play(SystemSoundType.alert);
      HapticFeedback.heavyImpact();
      OpporaScope.of(context).markStudied(q.pair.id);
    }
    setState(() {
      _selectedAnswer = guess;
      _results.add(correct);
    });
  }

  void _next() {
    if (_index + 1 >= _questions.length) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index += 1;
      _selectedAnswer = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('True or False'),
        actions: [
          IconButton(
            tooltip: 'New round',
            onPressed: _startNewRound,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: Responsive.pagePadding(context),
          child: ResponsiveContainer(
            maxWidth: AppConstants.maxReadingWidth,
            child: _finished
                ? _buildSummary(context, theme, colors)
                : _buildQuestion(context, theme, colors),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestion(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
  ) {
    final q = _questions[_index];
    final answered = _selectedAnswer != null;
    final wasCorrect = answered && _selectedAnswer == q.isOpposite;
    final isLast = _index + 1 == _questions.length;
    final correctSoFar = _results.where((r) => r).length;

    return ListView(
      children: [
        Row(
          children: [
            Text(
              'Question ${_index + 1} of ${_questions.length}',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            Text(
              '$correctSoFar correct',
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppTheme.successColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: (_index + 1) / _questions.length,
            minHeight: 7,
            backgroundColor: colors.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),

        // Two-word prompt card
        Card(
          color: colors.primaryContainer.withValues(alpha: 0.4),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xl,
            ),
            child: Column(
              children: [
                Text(
                  'ARE THESE WORDS OPPOSITES?',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: const Color(0xFF6D28D9),
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    _WordBadge(
                      word: q.firstWord,
                      color: const Color(0xFF6D28D9),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.help_outline_rounded, size: 20),
                    ),
                    _WordBadge(
                      word: q.secondWord,
                      color: AppTheme.oppositeAccent,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // True / False Buttons
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: answered ? null : () => _answer(true),
                style: FilledButton.styleFrom(
                  backgroundColor: answered && q.isOpposite
                      ? AppTheme.successColor
                      : const Color(0xFF15803D),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(56),
                ),
                icon: const Icon(Icons.check_rounded),
                label: const Text(
                  'True',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: FilledButton.icon(
                onPressed: answered ? null : () => _answer(false),
                style: FilledButton.styleFrom(
                  backgroundColor: answered && !q.isOpposite
                      ? AppTheme.successColor
                      : colors.error,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(56),
                ),
                icon: const Icon(Icons.close_rounded),
                label: const Text(
                  'False',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),

        // Instant Explanation
        if (answered) ...[
          const SizedBox(height: AppSpacing.lg),
          Card(
            color: (wasCorrect ? AppTheme.successColor : colors.error)
                .withValues(alpha: 0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              side: BorderSide(
                color: (wasCorrect ? AppTheme.successColor : colors.error)
                    .withValues(alpha: 0.4),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        wasCorrect
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        color:
                            wasCorrect ? AppTheme.successColor : colors.error,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        wasCorrect
                            ? 'Correct! Answer: ${q.isOpposite ? "True" : "False"}'
                            : 'Incorrect — Answer: ${q.isOpposite ? "True" : "False"}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color:
                              wasCorrect ? AppTheme.successColor : colors.error,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    q.explanation,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: _next,
            icon: Icon(
              isLast ? Icons.flag_rounded : Icons.arrow_forward_rounded,
            ),
            label: Text(isLast ? 'See Results' : 'Next Pair'),
          ),
        ],
      ],
    );
  }

  Widget _buildSummary(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
  ) {
    final score = _results.where((r) => r).length;
    final pct = ((score / _questions.length) * 100).round();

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
                  color: (pct >= 60
                          ? AppTheme.successColor
                          : AppTheme.highlightAccent)
                      .withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  pct >= 80
                      ? Icons.emoji_events_rounded
                      : Icons.thumb_up_alt_rounded,
                  size: 42,
                  color: pct >= 60
                      ? AppTheme.successColor
                      : AppTheme.highlightAccent,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                pct >= 80 ? 'Sharp Eye!' : 'Round Complete!',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'You scored $score out of ${_questions.length} ($pct%)',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: _startNewRound,
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Play Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrueFalseQuestion {
  const _TrueFalseQuestion({
    required this.pair,
    required this.firstWord,
    required this.secondWord,
    required this.isOpposite,
    required this.explanation,
  });

  final OppositePair pair;
  final String firstWord;
  final String secondWord;
  final bool isOpposite;
  final String explanation;
}

class _WordBadge extends StatelessWidget {
  const _WordBadge({required this.word, required this.color});

  final String word;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: color.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Text(
        word,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w900,
            ),
      ),
    );
  }
}
