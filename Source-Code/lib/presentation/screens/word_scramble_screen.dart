import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/opposite_pair.dart';
import '../widgets/oppora_scope.dart';

class WordScrambleScreen extends StatefulWidget {
  const WordScrambleScreen({super.key});

  @override
  State<WordScrambleScreen> createState() => _WordScrambleScreenState();
}

class _WordScrambleScreenState extends State<WordScrambleScreen> {
  static const int _wordsPerRound = 5;

  final Random _random = Random();
  Timer? _timer;

  WordDifficulty _level = WordDifficulty.beginner;
  List<OppositePair> _roundPairs = const [];
  int _index = 0;

  late String _targetWord;
  List<_LetterTileData> _available = [];
  List<_LetterTileData> _selected = [];

  int _timeLeft = 45;
  int _maxTime = 45;
  int _score = 0;
  int _coins = 0;
  int _hintsUsed = 0;
  int _solvedCount = 0;
  bool _roundStarted = false;
  bool _roundFinished = false;
  bool _wordSolved = false;
  bool _wordTimedOut = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int _secondsForLevel(WordDifficulty level) => switch (level) {
        WordDifficulty.beginner => 45,
        WordDifficulty.intermediate => 35,
        WordDifficulty.advanced => 25,
      };

  void _startRound(WordDifficulty level) {
    final controller = OpporaScope.of(context);
    var pool = controller.pairsForDifficulty(level);
    if (pool.length < _wordsPerRound) {
      pool = controller.allPairs;
    }
    final shuffled = List<OppositePair>.from(pool)..shuffle(_random);

    setState(() {
      _level = level;
      _roundPairs = shuffled.take(_wordsPerRound).toList();
      _index = 0;
      _score = 0;
      _coins = 0;
      _solvedCount = 0;
      _roundStarted = true;
      _roundFinished = false;
    });
    _setupCurrentWord();
  }

  void _setupCurrentWord() {
    _timer?.cancel();
    final pair = _roundPairs[_index];
    final target = pair.opposite.toUpperCase();
    final letters = List<_LetterTileData>.generate(
      target.length,
      (i) => _LetterTileData(id: i, char: target[i]),
    );
    _shuffleLetters(letters, target);

    final duration = _secondsForLevel(_level);
    setState(() {
      _targetWord = target;
      _available = letters;
      _selected = [];
      _hintsUsed = 0;
      _wordSolved = false;
      _wordTimedOut = false;
      _maxTime = duration;
      _timeLeft = duration;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_timeLeft <= 1) {
        timer.cancel();
        SystemSound.play(SystemSoundType.alert);
        setState(() {
          _timeLeft = 0;
          _wordTimedOut = true;
        });
      } else {
        setState(() => _timeLeft -= 1);
      }
    });
  }

  void _shuffleLetters(List<_LetterTileData> list, String target) {
    if (list.length <= 1) return;
    var tries = 0;
    do {
      list.shuffle(_random);
      tries += 1;
    } while (list.map((e) => e.char).join() == target && tries < 6);
  }

  void _tapAvailable(_LetterTileData tile) {
    if (_wordSolved || _wordTimedOut) return;
    SystemSound.play(SystemSoundType.click);
    setState(() {
      _available.removeWhere((t) => t.id == tile.id);
      _selected.add(tile);
    });
    _checkAutoComplete();
  }

  void _tapSelected(_LetterTileData tile) {
    if (_wordSolved || _wordTimedOut) return;
    setState(() {
      _selected.removeWhere((t) => t.id == tile.id);
      _available.add(tile);
    });
  }

  void _clearSelection() {
    if (_wordSolved || _wordTimedOut) return;
    setState(() {
      _available.addAll(_selected);
      _selected.clear();
    });
  }

  void _reshuffleAvailable() {
    if (_wordSolved || _wordTimedOut || _available.length <= 1) return;
    setState(() {
      _available.shuffle(_random);
    });
  }

  void _useHint() {
    if (_wordSolved || _wordTimedOut || _hintsUsed >= 2) return;
    final nextPos = _selected.length;
    if (nextPos >= _targetWord.length) return;
    final neededChar = _targetWord[nextPos];
    final matchIndex = _available.indexWhere((t) => t.char == neededChar);
    if (matchIndex == -1) return;

    final tile = _available[matchIndex];
    setState(() {
      _hintsUsed += 1;
      _available.removeAt(matchIndex);
      _selected.add(tile);
    });
    _checkAutoComplete();
  }

  void _checkAutoComplete() {
    if (_selected.length != _targetWord.length) return;
    final guess = _selected.map((t) => t.char).join();
    if (guess == _targetWord) {
      _timer?.cancel();
      HapticFeedback.lightImpact();
      final points = max(40, 100 + (_timeLeft * 3) - (_hintsUsed * 20));
      final earnedCoins = max(5, 20 - (_hintsUsed * 5) + (_timeLeft ~/ 10) * 5);
      OpporaScope.of(context).setMastered(_roundPairs[_index].id, true);
      setState(() {
        _wordSolved = true;
        _solvedCount += 1;
        _score += points;
        _coins += earnedCoins;
      });
    } else {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            duration: Duration(milliseconds: 900),
            content: Text('Not quite right — tap letters to rearrange!'),
          ),
        );
    }
  }

  void _nextWord() {
    if (_index + 1 >= _roundPairs.length) {
      _timer?.cancel();
      setState(() => _roundFinished = true);
      return;
    }
    setState(() => _index += 1);
    _setupCurrentWord();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Word Scramble'),
        actions: [
          if (_roundStarted && !_roundFinished)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.md),
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.warningColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.monetization_on_rounded,
                        size: 16,
                        color: AppTheme.warningColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$_coins',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.warningColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: Responsive.pagePadding(context),
          child: ResponsiveContainer(
            maxWidth: AppConstants.maxReadingWidth,
            child: !_roundStarted
                ? _buildLevelSelect(context, theme, colors)
                : _roundFinished
                    ? _buildRewardsSummary(context, theme, colors)
                    : _buildGameplay(context, theme, colors),
          ),
        ),
      ),
    );
  }

  Widget _buildLevelSelect(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
  ) {
    return ListView(
      children: [
        Text(
          'Choose Your Scramble Level',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Rearrange the letters to reveal each opposite word and earn coins.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final level in WordDifficulty.values) ...[
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _startRound(level),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _levelColor(level).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        level == WordDifficulty.beginner
                            ? Icons.eco_outlined
                            : level == WordDifficulty.intermediate
                                ? Icons.trending_up_rounded
                                : Icons.workspace_premium_rounded,
                        color: _levelColor(level),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            level.label,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '$_wordsPerRound words • ${_secondsForLevel(level)}s timer per word',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: () => _startRound(level),
                      style: FilledButton.styleFrom(
                        backgroundColor: _levelColor(level),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Play'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }

  Widget _buildGameplay(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
  ) {
    final pair = _roundPairs[_index];
    final timerColor = _timeLeft > _maxTime * 0.5
        ? AppTheme.successColor
        : _timeLeft > _maxTime * 0.25
            ? AppTheme.warningColor
            : colors.error;

    return ListView(
      children: [
        // HUD Row
        Row(
          children: [
            Chip(
              label: Text('${_level.label} • ${_index + 1}/$_wordsPerRound'),
              visualDensity: VisualDensity.compact,
            ),
            const Spacer(),
            Text(
              'Score: $_score',
              style: theme.textTheme.labelLarge?.copyWith(
                color: const Color(0xFF6D28D9),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(Icons.timer_outlined, size: 18, color: timerColor),
            const SizedBox(width: 4),
            Text(
              '${_timeLeft}s',
              style: theme.textTheme.labelLarge?.copyWith(
                color: timerColor,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: _timeLeft / _maxTime,
            minHeight: 6,
            color: timerColor,
            backgroundColor: colors.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Cue card
        Card(
          color: colors.primaryContainer.withValues(alpha: 0.4),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                Text(
                  'UNSCRAMBLE THE OPPOSITE OF',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: const Color(0xFF6D28D9),
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  pair.word,
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: const Color(0xFF6D28D9),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Meaning: ${pair.oppositeDefinition}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Answer slots
        Text(
          'Your Answer',
          textAlign: TextAlign.center,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (int i = 0; i < _targetWord.length; i++)
              i < _selected.length
                  ? _LetterChip(
                      char: _selected[i].char,
                      filled: true,
                      color: _wordSolved
                          ? AppTheme.successColor
                          : const Color(0xFF6D28D9),
                      onTap: () => _tapSelected(_selected[i]),
                    )
                  : Container(
                      width: 44,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest
                            .withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: colors.outlineVariant,
                          width: 1.4,
                        ),
                      ),
                      child: const Text(
                        '_',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // Scrambled letter bank
        if (!_wordSolved && !_wordTimedOut) ...[
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tile in _available)
                _LetterChip(
                  char: tile.char,
                  filled: false,
                  color: AppTheme.oppositeAccent,
                  onTap: () => _tapAvailable(tile),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              OutlinedButton.icon(
                onPressed: _hintsUsed < 2 ? _useHint : null,
                icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
                label: Text('Hint (${2 - _hintsUsed})'),
              ),
              OutlinedButton.icon(
                onPressed: _reshuffleAvailable,
                icon: const Icon(Icons.shuffle_rounded, size: 18),
                label: const Text('Shuffle'),
              ),
              TextButton.icon(
                onPressed: _selected.isNotEmpty ? _clearSelection : null,
                icon: const Icon(Icons.backspace_outlined, size: 18),
                label: const Text('Clear'),
              ),
            ],
          ),
        ] else ...[
          Card(
            color: (_wordSolved ? AppTheme.successColor : colors.error)
                .withValues(alpha: 0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              side: BorderSide(
                color: (_wordSolved ? AppTheme.successColor : colors.error)
                    .withValues(alpha: 0.4),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  Text(
                    _wordSolved
                        ? 'Brilliant! "${pair.opposite}" is correct!'
                        : 'Time’s up! The opposite word was "${pair.opposite}".',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color:
                          _wordSolved ? AppTheme.successColor : colors.error,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '“${pair.oppositeExample}”',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: _nextWord,
            icon: Icon(
              _index + 1 >= _roundPairs.length
                  ? Icons.emoji_events_rounded
                  : Icons.arrow_forward_rounded,
            ),
            label: Text(
              _index + 1 >= _roundPairs.length ? 'Claim Rewards' : 'Next Word',
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRewardsSummary(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
  ) {
    final badge = _solvedCount == _wordsPerRound
        ? 'Vocabulary Master'
        : _solvedCount >= 3
            ? 'Scramble Pro'
            : 'Word Apprentice';
    final stars = _solvedCount == _wordsPerRound
        ? 3
        : _solvedCount >= 3
            ? 2
            : 1;

    return Center(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 0; i < 3; i++)
                    Icon(
                      i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: 38,
                      color: AppTheme.warningColor,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                badge,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Solved $_solvedCount of $_wordsPerRound words on ${_level.label}',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Chip(
                    avatar: const Icon(
                      Icons.stars_rounded,
                      size: 18,
                      color: Color(0xFF6D28D9),
                    ),
                    label: Text('$_score XP'),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Chip(
                    avatar: const Icon(
                      Icons.monetization_on_rounded,
                      size: 18,
                      color: AppTheme.warningColor,
                    ),
                    label: Text('+$_coins coins'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => setState(() {
                      _roundStarted = false;
                      _roundFinished = false;
                    }),
                    icon: const Icon(Icons.layers_outlined),
                    label: const Text('Change Level'),
                  ),
                  FilledButton.icon(
                    onPressed: () => _startRound(_level),
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('Play Again'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _levelColor(WordDifficulty level) => switch (level) {
        WordDifficulty.beginner => AppTheme.successColor,
        WordDifficulty.intermediate => AppTheme.oppositeAccent,
        WordDifficulty.advanced => const Color(0xFF6D28D9),
      };
}

class _LetterTileData {
  const _LetterTileData({required this.id, required this.char});

  final int id;
  final String char;
}

class _LetterChip extends StatelessWidget {
  const _LetterChip({
    required this.char,
    required this.filled,
    required this.color,
    required this.onTap,
  });

  final String char;
  final bool filled;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? color : color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 44,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: filled ? color : color.withValues(alpha: 0.45),
              width: 1.5,
            ),
          ),
          child: Text(
            char,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: filled ? Colors.white : color,
            ),
          ),
        ),
      ),
    );
  }
}
