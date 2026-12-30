import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/opposite_pair.dart';
import '../widgets/highlighted_opposite_text.dart';
import '../widgets/oppora_scope.dart';

class FillBlankScreen extends StatefulWidget {
  const FillBlankScreen({super.key});

  @override
  State<FillBlankScreen> createState() => _FillBlankScreenState();
}

class _FillBlankScreenState extends State<FillBlankScreen> {
  static const int _roundSize = 5;

  final Random _random = Random();
  final TextEditingController _inputController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  List<OppositePair> _questions = const [];
  int _currentIndex = 0;
  int _correctCount = 0;
  int _hintStep = 0;
  bool _checked = false;
  bool _isCorrect = false;
  bool _isFinished = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _startNewSet();
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _startNewSet() {
    final controller = OpporaScope.of(context);
    final pool = List<OppositePair>.from(controller.allPairs)..shuffle(_random);
    setState(() {
      _questions = pool.take(_roundSize).toList();
      _currentIndex = 0;
      _correctCount = 0;
      _hintStep = 0;
      _checked = false;
      _isCorrect = false;
      _isFinished = false;
      _inputController.clear();
    });
  }

  void _checkAnswer() {
    if (_checked) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final pair = _questions[_currentIndex];
    final typed = _inputController.text.trim().toLowerCase();
    final correct = pair.contextAnswer.toLowerCase();
    final matched = typed == correct;

    setState(() {
      _checked = true;
      _isCorrect = matched;
      if (matched) _correctCount += 1;
    });

    final controller = OpporaScope.of(context);
    if (matched) {
      controller.setMastered(pair.id, true);
    } else {
      controller.markStudied(pair.id);
    }
  }

  void _revealHint() {
    if (_hintStep >= 2) return;
    setState(() => _hintStep += 1);
  }

  void _revealAnswer() {
    final pair = _questions[_currentIndex];
    setState(() {
      _inputController.text = pair.contextAnswer;
      _checked = true;
      _isCorrect = false;
    });
    OpporaScope.of(context).markStudied(pair.id);
  }

  void _nextQuestion() {
    if (_currentIndex + 1 >= _questions.length) {
      setState(() => _isFinished = true);
      return;
    }
    setState(() {
      _currentIndex += 1;
      _hintStep = 0;
      _checked = false;
      _isCorrect = false;
      _inputController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fill in the Blank'),
        actions: [
          IconButton(
            tooltip: 'Restart exercise',
            onPressed: _startNewSet,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: Responsive.pagePadding(context),
          child: ResponsiveContainer(
            maxWidth: AppConstants.maxReadingWidth,
            child: _isFinished
                ? _buildSummary(context)
                : _buildExercise(context, theme, colors),
          ),
        ),
      ),
    );
  }

  Widget _buildExercise(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
  ) {
    final pair = _questions[_currentIndex];
    final answer = pair.contextAnswer;
    final cueWord = pair.contextDistractor;
    final meaningHint = answer.toLowerCase() == pair.word.toLowerCase()
        ? pair.wordDefinition
        : pair.oppositeDefinition;
    final completedSentence = pair.contextSentence.replaceAll('_____', answer);
    final isLast = _currentIndex + 1 == _questions.length;

    return ListView(
      children: [
        // Progress header
        Row(
          children: [
            Text(
              'Question ${_currentIndex + 1} of ${_questions.length}',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            Text(
              '$_correctCount correct',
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
            value: (_currentIndex + 1) / _questions.length,
            minHeight: 7,
            backgroundColor: colors.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Prompt Card
        Card(
          color: colors.primaryContainer.withValues(alpha: 0.4),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6D28D9).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'OPPOSITE OF: ${cueWord.toUpperCase()}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: const Color(0xFF6D28D9),
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _checked
                    ? HighlightedOppositeText(
                        text: completedSentence,
                        word: pair.word,
                        opposite: pair.opposite,
                        style: theme.textTheme.titleLarge?.copyWith(
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : Text(
                        pair.contextSentence,
                        style: theme.textTheme.titleLarge?.copyWith(
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${pair.category} • ${pair.partOfSpeech} • ${pair.difficulty.label}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Answer Input Form with validation
        Form(
          key: _formKey,
          child: TextFormField(
            controller: _inputController,
            enabled: !_checked,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _checkAnswer(),
            validator: (value) {
              final text = (value ?? '').trim();
              if (text.isEmpty) {
                return 'Please type an opposite word before checking';
              }
              if (text.length < 2) {
                return 'Enter at least 2 letters';
              }
              return null;
            },
            decoration: const InputDecoration(
              labelText: 'Type the missing opposite word',
              hintText: 'e.g. calm, bright, ancient…',
              prefixIcon: Icon(Icons.edit_outlined),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Progressive Hints
        if (_hintStep > 0) ...[
          Card(
            color: AppTheme.warningColor.withValues(alpha: 0.08),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              side: BorderSide(
                color: AppTheme.warningColor.withValues(alpha: 0.35),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 18,
                        color: AppTheme.warningColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Hint',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: AppTheme.warningColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Starts with "${answer[0].toUpperCase()}" and has ${answer.length} letters.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (_hintStep >= 2) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Meaning: $meaningHint',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],

        // Action Buttons
        if (!_checked) ...[
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _checkAnswer,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF6D28D9),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Check Answer'),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              OutlinedButton.icon(
                onPressed: _hintStep >= 2 ? null : _revealHint,
                icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
                label: Text(_hintStep == 0 ? 'Hint' : 'More hint'),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _revealAnswer,
              child: const Text('Show answer'),
            ),
          ),
        ] else ...[
          // Instant feedback & explanation
          Card(
            color: (_isCorrect ? AppTheme.successColor : colors.error)
                .withValues(alpha: 0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              side: BorderSide(
                color: (_isCorrect ? AppTheme.successColor : colors.error)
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
                        _isCorrect
                            ? Icons.check_circle_rounded
                            : Icons.info_outline_rounded,
                        color:
                            _isCorrect ? AppTheme.successColor : colors.error,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _isCorrect
                              ? 'Correct! Well done.'
                              : 'The correct opposite is "$answer".',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: _isCorrect
                                ? AppTheme.successColor
                                : colors.error,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  HighlightedOppositeText(
                    text: pair.simpleUsageExplanation,
                    word: pair.word,
                    opposite: pair.opposite,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: _nextQuestion,
            icon: Icon(
              isLast ? Icons.flag_rounded : Icons.arrow_forward_rounded,
            ),
            label: Text(isLast ? 'See Results' : 'Next Sentence'),
          ),
        ],
      ],
    );
  }

  Widget _buildSummary(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final pct = ((_correctCount / _questions.length) * 100).round();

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
                      : Icons.auto_stories_rounded,
                  size: 42,
                  color: pct >= 60
                      ? AppTheme.successColor
                      : AppTheme.highlightAccent,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                pct >= 80 ? 'Awesome Writing!' : 'Exercise Complete!',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'You completed $_correctCount of ${_questions.length} sentences ($pct%)',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: _startNewSet,
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Practice Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
