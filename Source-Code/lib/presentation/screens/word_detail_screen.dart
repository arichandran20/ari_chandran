import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/services/tts_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/opposite_pair.dart';
import '../widgets/highlighted_opposite_text.dart';
import '../widgets/oppora_scope.dart';
import '../widgets/pronunciation_control_bar.dart';

class WordDetailScreen extends StatefulWidget {
  const WordDetailScreen({
    super.key,
    required this.initialPair,
    this.pairSequence,
  });

  final OppositePair initialPair;
  final List<OppositePair>? pairSequence;

  @override
  State<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends State<WordDetailScreen> {
  late OppositePair _currentPair;
  late int _currentIndex;
  bool _markedInitial = false;
  String? _speakingKey;
  SpeechSpeed _speechSpeed = TtsService.instance.speed;

  @override
  void initState() {
    super.initState();
    _currentPair = widget.initialPair;
    final sequence = widget.pairSequence;
    _currentIndex = sequence == null
        ? -1
        : sequence.indexWhere((p) => p.id == widget.initialPair.id);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_markedInitial) {
      _markedInitial = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          OpporaScope.of(context).markStudied(_currentPair.id);
        }
      });
    }
  }

  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  void _goToIndex(int index) {
    final sequence = widget.pairSequence;
    if (sequence == null || index < 0 || index >= sequence.length) return;
    TtsService.instance.stop();
    setState(() {
      _currentIndex = index;
      _currentPair = sequence[index];
      _speakingKey = null;
    });
    OpporaScope.of(context).markStudied(_currentPair.id);
  }

  void _openRelatedPair(OppositePair related) {
    TtsService.instance.stop();
    setState(() {
      _currentPair = related;
      final sequence = widget.pairSequence;
      _currentIndex =
          sequence == null ? -1 : sequence.indexWhere((p) => p.id == related.id);
      _speakingKey = null;
    });
    OpporaScope.of(context).markStudied(related.id);
  }

  Future<void> _speak(
    String key,
    String text, {
    SpeechSpeed? speedOverride,
  }) async {
    setState(() => _speakingKey = key);
    final ok = await TtsService.instance.speak(
      text,
      speedOverride: speedOverride,
    );
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Pronunciation: "$text"')),
        );
    }
    await Future<void>.delayed(
      Duration(
        milliseconds: (speedOverride ?? _speechSpeed) == SpeechSpeed.slow
            ? 1400
            : 900,
      ),
    );
    if (mounted && _speakingKey == key) {
      setState(() => _speakingKey = null);
    }
  }

  Future<void> _stopSpeaking() async {
    await TtsService.instance.stop();
    if (mounted) {
      setState(() => _speakingKey = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = OpporaScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSaved = controller.isSaved(_currentPair.id);
    final isMastered = controller.isMastered(_currentPair.id);
    final sequence = widget.pairSequence;
    final hasPrev = sequence != null && _currentIndex > 0;
    final hasNext = sequence != null &&
        _currentIndex >= 0 &&
        _currentIndex < sequence.length - 1;

    final relatedPairs = controller
        .pairsForCategory(_currentPair.category)
        .where((pair) => pair.id != _currentPair.id)
        .take(5)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('${_currentPair.word} ↔ ${_currentPair.opposite}'),
        actions: [
          IconButton(
            tooltip: 'Listen to both words',
            onPressed: () => _speak(
              'both',
              '${_currentPair.word}. Opposite: ${_currentPair.opposite}.',
            ),
            icon: Icon(
              _speakingKey == 'both'
                  ? Icons.graphic_eq_rounded
                  : Icons.volume_up_rounded,
            ),
          ),
          IconButton(
            tooltip: isSaved ? 'Remove from saved' : 'Save pair',
            onPressed: () => controller.toggleSaved(_currentPair.id),
            icon: Icon(
              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: isSaved ? AppTheme.highlightAccent : null,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: Responsive.pagePadding(context),
          child: ResponsiveContainer(
            maxWidth: AppConstants.maxReadingWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Word Type / Category / Difficulty metadata tags
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Chip(
                      avatar: const Icon(Icons.label_outline_rounded, size: 16),
                      label: Text('Word type: ${_currentPair.partOfSpeech}'),
                    ),
                    Chip(
                      avatar: const Icon(Icons.folder_outlined, size: 16),
                      label: Text(_currentPair.category),
                    ),
                    Chip(
                      label: Text(_currentPair.difficulty.label),
                    ),
                    if (isMastered)
                      const Chip(
                        avatar: Icon(
                          Icons.verified_rounded,
                          size: 16,
                          color: AppTheme.successColor,
                        ),
                        label: Text('Mastered'),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Pronunciation controls with slow speed for beginners
                PronunciationControlBar(
                  speed: _speechSpeed,
                  isSpeaking: _speakingKey != null,
                  onSpeedChanged: (speed) async {
                    setState(() => _speechSpeed = speed);
                    await TtsService.instance.setSpeed(speed);
                  },
                  onListenNormal: () => _speak(
                    'both',
                    '${_currentPair.word}. Opposite: ${_currentPair.opposite}.',
                    speedOverride: _speechSpeed,
                  ),
                  onListenSlow: () => _speak(
                    'both_slow',
                    '${_currentPair.word}. Opposite: ${_currentPair.opposite}.',
                    speedOverride: SpeechSpeed.slow,
                  ),
                  onStop: _stopSpeaking,
                ),
                const SizedBox(height: AppSpacing.md),

                // Original Word & Opposite Word cards with Meaning, Pronunciation, Example & TTS
                LayoutBuilder(
                  builder: (context, constraints) {
                    final sideBySide = constraints.maxWidth >= 560;
                    final wordCard = _DefinitionCard(
                      label: 'ORIGINAL WORD',
                      term: _currentPair.word,
                      phonetic: _currentPair.wordPhonetic,
                      wordType: _currentPair.partOfSpeech,
                      definition: _currentPair.wordDefinition,
                      example: _currentPair.wordExample,
                      accent: colors.primary,
                      isSpeakingWord: _speakingKey == 'word',
                      isSpeakingExample: _speakingKey == 'word_ex',
                      onSpeakWord: () => _speak('word', _currentPair.word),
                      onSpeakExample: () =>
                          _speak('word_ex', _currentPair.wordExample),
                    );
                    final oppositeCard = _DefinitionCard(
                      label: 'OPPOSITE WORD',
                      term: _currentPair.opposite,
                      phonetic: _currentPair.oppositePhonetic,
                      wordType: _currentPair.partOfSpeech,
                      definition: _currentPair.oppositeDefinition,
                      example: _currentPair.oppositeExample,
                      accent: AppTheme.oppositeAccent,
                      isSpeakingWord: _speakingKey == 'opp',
                      isSpeakingExample: _speakingKey == 'opp_ex',
                      onSpeakWord: () => _speak('opp', _currentPair.opposite),
                      onSpeakExample: () =>
                          _speak('opp_ex', _currentPair.oppositeExample),
                    );

                    if (sideBySide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: wordCard),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: oppositeCard),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        wordCard,
                        const SizedBox(height: AppSpacing.sm),
                        oppositeCard,
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.md),

                // 3 Easy Example Sentences with colour-highlighted opposites
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.format_quote_rounded,
                              size: 20,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Easy Example Sentences',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            _ColourLegendDot(
                              label: _currentPair.word,
                              color: const Color(0xFF6D28D9),
                            ),
                            _ColourLegendDot(
                              label: _currentPair.opposite,
                              color: AppTheme.oppositeAccent,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        for (int i = 0;
                            i < _currentPair.easyExamples.length;
                            i++) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerHighest
                                  .withValues(alpha: 0.42),
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusSm),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 22,
                                  height: 22,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: colors.primary.withValues(alpha: 0.14),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${i + 1}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: HighlightedOppositeText(
                                    text: _currentPair.easyExamples[i],
                                    word: _currentPair.word,
                                    opposite: _currentPair.opposite,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Read sentence',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => _speak(
                                    'ex_$i',
                                    _currentPair.easyExamples[i],
                                  ),
                                  icon: Icon(
                                    _speakingKey == 'ex_$i'
                                        ? Icons.graphic_eq_rounded
                                        : Icons.volume_up_outlined,
                                    size: 18,
                                    color: colors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (i < _currentPair.easyExamples.length - 1)
                            const SizedBox(height: AppSpacing.xs),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Usage tip card (simple English explanation)
                Card(
                  color: colors.tertiaryContainer.withValues(alpha: 0.45),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.xs),
                          decoration: BoxDecoration(
                            color: colors.tertiary.withValues(alpha: 0.16),
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusSm),
                          ),
                          child: Icon(
                            Icons.lightbulb_outline_rounded,
                            color: colors.tertiary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Simple English Usage Guide',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              HighlightedOppositeText(
                                text: _currentPair.simpleUsageExplanation,
                                word: _currentPair.word,
                                opposite: _currentPair.opposite,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Quick context check
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quick Context Check',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _currentPair.contextSentence,
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _InlineRevealAnswer(answer: _currentPair.contextAnswer),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Related words section
                if (relatedPairs.isNotEmpty) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.hub_outlined,
                                size: 18,
                                color: colors.primary,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                'Related Words',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'More opposite pairs in ${_currentPair.category}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: [
                              for (final related in relatedPairs)
                                ActionChip(
                                  avatar: const Icon(
                                    Icons.swap_horiz_rounded,
                                    size: 16,
                                  ),
                                  label: Text(
                                    '${related.word} ↔ ${related.opposite}',
                                  ),
                                  onPressed: () => _openRelatedPair(related),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],

                // Actions
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    FilledButton.icon(
                      onPressed: () =>
                          controller.toggleMastered(_currentPair.id),
                      style: isMastered
                          ? FilledButton.styleFrom(
                              backgroundColor: AppTheme.successColor,
                              foregroundColor: Colors.white,
                            )
                          : null,
                      icon: Icon(
                        isMastered
                            ? Icons.check_circle_rounded
                            : Icons.check_circle_outline_rounded,
                      ),
                      label: Text(isMastered ? 'Mastered' : 'Mark as mastered'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => controller.toggleSaved(_currentPair.id),
                      icon: Icon(
                        isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                      ),
                      label: Text(isSaved ? 'Saved' : 'Save for review'),
                    ),
                  ],
                ),

                if (sequence != null && sequence.length > 1) ...[
                  const SizedBox(height: AppSpacing.xl),
                  const Divider(),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed:
                            hasPrev ? () => _goToIndex(_currentIndex - 1) : null,
                        icon: const Icon(Icons.arrow_back_rounded),
                        label: const Text('Previous'),
                      ),
                      const Spacer(),
                      Text(
                        '${_currentIndex + 1} / ${sequence.length}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed:
                            hasNext ? () => _goToIndex(_currentIndex + 1) : null,
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: const Text('Next'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ColourLegendDot extends StatelessWidget {
  const _ColourLegendDot({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _DefinitionCard extends StatelessWidget {
  const _DefinitionCard({
    required this.label,
    required this.term,
    required this.phonetic,
    required this.wordType,
    required this.definition,
    required this.example,
    required this.accent,
    required this.isSpeakingWord,
    required this.isSpeakingExample,
    required this.onSpeakWord,
    required this.onSpeakExample,
  });

  final String label;
  final String term;
  final String phonetic;
  final String wordType;
  final String definition;
  final String example;
  final Color accent;
  final bool isSpeakingWord;
  final bool isSpeakingExample;
  final VoidCallback onSpeakWord;
  final VoidCallback onSpeakExample;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: accent.withValues(alpha: 0.35), width: 1.4),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton.filledTonal(
                  tooltip: 'Pronounce $term',
                  visualDensity: VisualDensity.compact,
                  onPressed: onSpeakWord,
                  style: IconButton.styleFrom(
                    backgroundColor: accent.withValues(alpha: 0.12),
                    foregroundColor: accent,
                  ),
                  icon: Icon(
                    isSpeakingWord
                        ? Icons.graphic_eq_rounded
                        : Icons.volume_up_rounded,
                    size: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              term,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: accent,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              '$phonetic  •  $wordType',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Meaning',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              definition,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm + 2),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Example sentence',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: onSpeakExample,
                        borderRadius: BorderRadius.circular(999),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            isSpeakingExample
                                ? Icons.graphic_eq_rounded
                                : Icons.volume_up_outlined,
                            size: 16,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '“$example”',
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
    );
  }
}

class _InlineRevealAnswer extends StatefulWidget {
  const _InlineRevealAnswer({required this.answer});

  final String answer;

  @override
  State<_InlineRevealAnswer> createState() => _InlineRevealAnswerState();
}

class _InlineRevealAnswerState extends State<_InlineRevealAnswer> {
  bool _revealed = false;

  @override
  void didUpdateWidget(covariant _InlineRevealAnswer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.answer != widget.answer) {
      _revealed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_revealed) {
      return OutlinedButton.icon(
        onPressed: () => setState(() => _revealed = true),
        icon: const Icon(Icons.visibility_outlined, size: 18),
        label: const Text('Reveal answer'),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.successColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppTheme.successColor.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 18,
            color: AppTheme.successColor,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            'Answer: ${widget.answer}',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppTheme.successColor,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
