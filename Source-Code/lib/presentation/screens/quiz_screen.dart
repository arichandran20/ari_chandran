import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/opposite_pair.dart';
import '../../domain/entities/quiz_question.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/oppora_scope.dart';
import '../widgets/quiz_option_tile.dart';

enum _QuizStage { setup, active, summary }

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  _QuizStage _stage = _QuizStage.setup;
  QuizMode _mode = QuizMode.matchOpposite;
  String? _selectedCategory;
  WordDifficulty? _selectedDifficulty;
  int _questionCount = AppConstants.defaultQuizLength;

  List<QuizQuestion> _questions = const [];
  List<QuizAnswerRecord> _records = [];
  int _currentIndex = 0;
  String? _selectedOption;

  void _startQuiz() {
    final controller = OpporaScope.of(context);
    final questions = controller.generateQuiz(
      mode: _mode,
      category: _selectedCategory,
      difficulty: _selectedDifficulty,
      questionCount: _questionCount,
    );
    setState(() {
      _questions = questions;
      _records = [];
      _currentIndex = 0;
      _selectedOption = null;
      _stage = _QuizStage.active;
    });
  }

  void _selectOption(String option) {
    if (_selectedOption != null) return;
    final question = _questions[_currentIndex];
    final record = QuizAnswerRecord(
      question: question,
      selectedAnswer: option,
    );
    setState(() {
      _selectedOption = option;
      _records.add(record);
    });
    if (record.isCorrect) {
      OpporaScope.of(context).markStudied(question.pair.id);
    }
  }

  void _nextQuestion() {
    if (_currentIndex + 1 >= _questions.length) {
      final score = _records.where((r) => r.isCorrect).length;
      OpporaScope.of(context).recordQuizResult(
        QuizResult(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          mode: _mode,
          score: score,
          total: _questions.length,
          completedAt: DateTime.now(),
          category: _selectedCategory,
        ),
      );
      setState(() => _stage = _QuizStage.summary);
      return;
    }
    setState(() {
      _currentIndex += 1;
      _selectedOption = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: Responsive.pagePadding(context),
        child: ResponsiveContainer(
          maxWidth: AppConstants.maxReadingWidth,
          child: switch (_stage) {
            _QuizStage.setup => _buildSetup(context),
            _QuizStage.active => _buildActive(context),
            _QuizStage.summary => _buildSummary(context),
          },
        ),
      ),
    );
  }

  Widget _buildSetup(BuildContext context) {
    final controller = OpporaScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              Text('Quiz Practice', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 2),
              Text(
                'Check your understanding with instant feedback and explanations',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
        Text('Quiz Mode', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        for (final mode in QuizMode.values) ...[
          Card(
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              side: BorderSide(
                color: _mode == mode
                    ? colors.primary
                    : colors.outlineVariant.withValues(alpha: 0.6),
                width: _mode == mode ? 1.8 : 1,
              ),
            ),
            child: InkWell(
              onTap: () => setState(() => _mode = mode),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: (_mode == mode
                                ? colors.primary
                                : colors.surfaceContainerHighest)
                            .withValues(alpha: _mode == mode ? 0.14 : 1),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      ),
                      child: Icon(
                        mode == QuizMode.matchOpposite
                            ? Icons.swap_horiz_rounded
                            : Icons.menu_book_rounded,
                        color: _mode == mode
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mode.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            mode.subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      _mode == mode
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: _mode == mode
                          ? colors.primary
                          : colors.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        const SizedBox(height: AppSpacing.md),
        Text('Category', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        CategoryChipBar(
          categories: controller.categories,
          selectedCategory: _selectedCategory,
          onSelected: (cat) => setState(() => _selectedCategory = cat),
        ),
        const SizedBox(height: AppSpacing.md),
        Text('Difficulty', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            ChoiceChip(
              label: const Text('Any'),
              selected: _selectedDifficulty == null,
              onSelected: (_) => setState(() => _selectedDifficulty = null),
            ),
            for (final difficulty in WordDifficulty.values)
              ChoiceChip(
                label: Text(difficulty.label),
                selected: _selectedDifficulty == difficulty,
                onSelected: (_) =>
                    setState(() => _selectedDifficulty = difficulty),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text('Number of Questions', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 5, label: Text('5')),
            ButtonSegment(value: 8, label: Text('8')),
            ButtonSegment(value: 10, label: Text('10')),
          ],
          selected: {_questionCount},
          onSelectionChanged: (selection) =>
              setState(() => _questionCount = selection.first),
        ),
        const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        FilledButton.icon(
          onPressed: _startQuiz,
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Start Quiz'),
        ),
      ],
    );
  }

  Widget _buildActive(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final question = _questions[_currentIndex];
    final answered = _selectedOption != null;
    final isLast = _currentIndex + 1 == _questions.length;
    const labels = ['A', 'B', 'C', 'D'];

    return ListView(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Exit quiz',
              onPressed: () => setState(() => _stage = _QuizStage.setup),
              icon: const Icon(Icons.close_rounded),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (_currentIndex + 1) / _questions.length,
                  minHeight: 8,
                  backgroundColor: colors.surfaceContainerHighest,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              '${_currentIndex + 1}/${_questions.length}',
              style: theme.textTheme.labelLarge,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          color: colors.primaryContainer.withValues(alpha: 0.42),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  question.mode == QuizMode.matchOpposite
                      ? 'SELECT THE OPPOSITE WORD'
                      : 'COMPLETE THE SENTENCE',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  question.prompt,
                  style: question.mode == QuizMode.matchOpposite
                      ? theme.textTheme.displaySmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        )
                      : theme.textTheme.titleLarge?.copyWith(height: 1.4),
                ),
                if (question.mode == QuizMode.matchOpposite) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Hint: ${question.pair.partOfSpeech} • ${question.pair.category}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (int i = 0; i < question.options.length; i++) ...[
          QuizOptionTile(
            label: question.options[i],
            indexLabel: labels[i],
            state: _optionStateFor(question, question.options[i]),
            onTap: answered ? null : () => _selectOption(question.options[i]),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (answered) ...[
          const SizedBox(height: AppSpacing.xs),
          Card(
            color: (_selectedOption!.toLowerCase() ==
                        question.correctAnswer.toLowerCase()
                    ? AppTheme.successColor
                    : colors.error)
                .withValues(alpha: 0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              side: BorderSide(
                color: (_selectedOption!.toLowerCase() ==
                            question.correctAnswer.toLowerCase()
                        ? AppTheme.successColor
                        : colors.error)
                    .withValues(alpha: 0.35),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedOption!.toLowerCase() ==
                            question.correctAnswer.toLowerCase()
                        ? 'Correct!'
                        : 'Not quite — the answer is "${question.correctAnswer}"',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: _selectedOption!.toLowerCase() ==
                              question.correctAnswer.toLowerCase()
                          ? AppTheme.successColor
                          : colors.error,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(question.explanation, style: theme.textTheme.bodyMedium),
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
            label: Text(isLast ? 'View Results' : 'Next Question'),
          ),
        ],
      ],
    );
  }

  QuizOptionState _optionStateFor(QuizQuestion question, String option) {
    final selected = _selectedOption;
    if (selected == null) return QuizOptionState.idle;
    final isOptionCorrect =
        option.toLowerCase() == question.correctAnswer.toLowerCase();
    final isOptionSelected = option.toLowerCase() == selected.toLowerCase();

    if (isOptionSelected && isOptionCorrect) {
      return QuizOptionState.selectedCorrect;
    }
    if (isOptionSelected && !isOptionCorrect) {
      return QuizOptionState.selectedWrong;
    }
    if (isOptionCorrect) {
      return QuizOptionState.revealedCorrect;
    }
    return QuizOptionState.dimmed;
  }

  Widget _buildSummary(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final score = _records.where((r) => r.isCorrect).length;
    final total = _records.length;
    final percentage = total == 0 ? 0 : ((score / total) * 100).round();
    final headline = percentage >= 80
        ? 'Outstanding work!'
        : percentage >= 60
            ? 'Great progress!'
            : 'Good warm-up!';

    return ListView(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: (percentage >= 60
                            ? AppTheme.successColor
                            : AppTheme.highlightAccent)
                        .withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    percentage >= 80
                        ? Icons.emoji_events_rounded
                        : Icons.trending_up_rounded,
                    size: 40,
                    color: percentage >= 60
                        ? AppTheme.successColor
                        : AppTheme.highlightAccent,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(headline, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(
                  'You scored $score out of $total ($percentage%)',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  alignment: WrapAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () =>
                          setState(() => _stage = _QuizStage.setup),
                      icon: const Icon(Icons.tune_rounded),
                      label: const Text('Change settings'),
                    ),
                    FilledButton.icon(
                      onPressed: _startQuiz,
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('Play again'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Answer Review', style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        for (final record in _records) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    record.isCorrect
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    color: record.isCorrect
                        ? AppTheme.successColor
                        : colors.error,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${record.question.pair.word} ↔ ${record.question.pair.opposite}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          record.isCorrect
                              ? 'Your answer: ${record.selectedAnswer}'
                              : 'Your answer: ${record.selectedAnswer} • Correct: ${record.question.correctAnswer}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }
}
