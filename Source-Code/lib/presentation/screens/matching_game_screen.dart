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

class MatchingGameScreen extends StatefulWidget {
  const MatchingGameScreen({super.key});

  @override
  State<MatchingGameScreen> createState() => _MatchingGameScreenState();
}

class _MatchingGameScreenState extends State<MatchingGameScreen> {
  static const int _roundSeconds = 60;
  static const int _pairsPerRound = 5;

  final Random _random = Random();
  Timer? _timer;

  List<OppositePair> _pairs = const [];
  List<OppositePair> _shuffledOpposites = const [];
  final Set<String> _matchedIds = <String>{};

  String? _selectedWordId;
  String? _wrongFlashId;
  int _score = 0;
  int _combo = 0;
  int _timeLeft = _roundSeconds;
  bool _isGameOver = false;
  bool _gameWon = false;
  bool _soundEnabled = true;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _startNewRound();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startNewRound() {
    _timer?.cancel();
    final controller = OpporaScope.of(context);
    final pool = List<OppositePair>.from(controller.allPairs)..shuffle(_random);
    final roundPairs = pool.take(_pairsPerRound).toList();
    final opposites = List<OppositePair>.from(roundPairs)..shuffle(_random);

    setState(() {
      _pairs = roundPairs;
      _shuffledOpposites = opposites;
      _matchedIds.clear();
      _selectedWordId = null;
      _wrongFlashId = null;
      _score = 0;
      _combo = 0;
      _timeLeft = _roundSeconds;
      _isGameOver = false;
      _gameWon = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_timeLeft <= 1) {
        timer.cancel();
        setState(() {
          _timeLeft = 0;
          _isGameOver = true;
          _gameWon = false;
        });
        _playErrorSound();
      } else {
        setState(() => _timeLeft -= 1);
      }
    });
  }

  void _playMatchSound() {
    if (!_soundEnabled) return;
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.lightImpact();
  }

  void _playErrorSound() {
    if (!_soundEnabled) return;
    SystemSound.play(SystemSoundType.alert);
    HapticFeedback.heavyImpact();
  }

  void _attemptMatch(String draggedPairId, String targetPairId) {
    if (_isGameOver || _matchedIds.contains(targetPairId)) return;

    if (draggedPairId == targetPairId) {
      _playMatchSound();
      final controller = OpporaScope.of(context);
      controller.setMastered(targetPairId, true);

      final nextCombo = _combo + 1;
      final points = 100 + (nextCombo > 1 ? 25 * (nextCombo - 1) : 0);

      setState(() {
        _matchedIds.add(targetPairId);
        _selectedWordId = null;
        _combo = nextCombo;
        _score += points;
      });

      if (_matchedIds.length == _pairs.length) {
        _timer?.cancel();
        final timeBonus = _timeLeft * 5;
        setState(() {
          _score += timeBonus;
          _isGameOver = true;
          _gameWon = true;
        });
      }
    } else {
      _playErrorSound();
      setState(() {
        _combo = 0;
        _score = max(0, _score - 15);
        _wrongFlashId = targetPairId;
        _selectedWordId = null;
      });
      Future<void>.delayed(const Duration(milliseconds: 420), () {
        if (mounted && _wrongFlashId == targetPairId) {
          setState(() => _wrongFlashId = null);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final timerColor = _timeLeft > 30
        ? AppTheme.successColor
        : _timeLeft > 15
            ? AppTheme.warningColor
            : colors.error;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Match the Opposites'),
        actions: [
          IconButton(
            tooltip: _soundEnabled ? 'Mute sound' : 'Enable sound',
            onPressed: () => setState(() => _soundEnabled = !_soundEnabled),
            icon: Icon(
              _soundEnabled
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
            ),
          ),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Score, Combo & Timer bar
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm + 2,
                    ),
                    child: Row(
                      children: [
                        _HudPill(
                          icon: Icons.stars_rounded,
                          label: 'Score',
                          value: '$_score',
                          color: const Color(0xFF6D28D9),
                        ),
                        const Spacer(),
                        if (_combo > 1) ...[
                          _HudPill(
                            icon: Icons.local_fire_department_rounded,
                            label: 'Combo',
                            value: '${_combo}x',
                            color: AppTheme.highlightAccent,
                          ),
                          const Spacer(),
                        ],
                        _HudPill(
                          icon: Icons.timer_outlined,
                          label: 'Time',
                          value: '${_timeLeft}s',
                          color: timerColor,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: _timeLeft / _roundSeconds,
                    minHeight: 6,
                    color: timerColor,
                    backgroundColor: colors.surfaceContainerHighest,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),

                if (_isGameOver)
                  Expanded(child: _buildResultCard(context))
                else ...[
                  Text(
                    'Drag each purple word onto its teal opposite (or tap both to pair).',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left column: Draggable Words
                        Expanded(
                          child: ListView.separated(
                            itemCount: _pairs.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (context, index) {
                              final pair = _pairs[index];
                              final matched = _matchedIds.contains(pair.id);
                              final selected = _selectedWordId == pair.id;
                              return _buildDraggableWord(
                                context,
                                pair,
                                matched,
                                selected,
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        // Right column: DragTarget Opposites
                        Expanded(
                          child: ListView.separated(
                            itemCount: _shuffledOpposites.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (context, index) {
                              final pair = _shuffledOpposites[index];
                              final matched = _matchedIds.contains(pair.id);
                              final wrong = _wrongFlashId == pair.id;
                              return _buildTargetOpposite(
                                context,
                                pair,
                                matched,
                                wrong,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDraggableWord(
    BuildContext context,
    OppositePair pair,
    bool matched,
    bool selected,
  ) {
    final child = _WordTile(
      text: pair.word,
      accent: const Color(0xFF6D28D9),
      matched: matched,
      selected: selected,
      icon: matched ? Icons.check_circle_rounded : Icons.drag_indicator_rounded,
    );

    if (matched) return child;

    return GestureDetector(
      onTap: () => setState(
        () => _selectedWordId = selected ? null : pair.id,
      ),
      child: Draggable<String>(
        data: pair.id,
        feedback: Material(
          color: Colors.transparent,
          elevation: 8,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: SizedBox(
            width: 156,
            child: _WordTile(
              text: pair.word,
              accent: const Color(0xFF6D28D9),
              matched: false,
              selected: true,
              icon: Icons.open_with_rounded,
            ),
          ),
        ),
        childWhenDragging: Opacity(opacity: 0.35, child: child),
        child: child,
      ),
    );
  }

  Widget _buildTargetOpposite(
    BuildContext context,
    OppositePair pair,
    bool matched,
    bool wrongFlash,
  ) {
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => !matched,
      onAcceptWithDetails: (details) => _attemptMatch(details.data, pair.id),
      builder: (context, candidates, _) {
        final hovering = candidates.isNotEmpty;
        return GestureDetector(
          onTap: () {
            if (!matched && _selectedWordId != null) {
              _attemptMatch(_selectedWordId!, pair.id);
            }
          },
          child: AnimatedScale(
            scale: hovering ? 1.05 : 1.0,
            duration: const Duration(milliseconds: 160),
            child: _WordTile(
              text: pair.opposite,
              accent: wrongFlash
                  ? Theme.of(context).colorScheme.error
                  : AppTheme.oppositeAccent,
              matched: matched,
              selected: hovering || wrongFlash,
              icon: matched
                  ? Icons.check_circle_rounded
                  : wrongFlash
                      ? Icons.close_rounded
                      : Icons.radio_button_unchecked_rounded,
            ),
          ),
        );
      },
    );
  }

  Widget _buildResultCard(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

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
                  color: (_gameWon
                          ? AppTheme.successColor
                          : AppTheme.highlightAccent)
                      .withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _gameWon ? Icons.emoji_events_rounded : Icons.timer_off_rounded,
                  size: 44,
                  color: _gameWon
                      ? AppTheme.successColor
                      : AppTheme.highlightAccent,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                _gameWon ? 'Perfect Match!' : 'Time’s Up!',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Matched ${_matchedIds.length} of ${_pairs.length} pairs',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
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
              if (_gameWon && _timeLeft > 0)
                Text(
                  'Includes +${_timeLeft * 5} time bonus!',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppTheme.successColor,
                    fontWeight: FontWeight.w700,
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

class _WordTile extends StatelessWidget {
  const _WordTile({
    required this.text,
    required this.accent,
    required this.matched,
    required this.selected,
    required this.icon,
  });

  final String text;
  final Color accent;
  final bool matched;
  final bool selected;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = matched
        ? AppTheme.successColor.withValues(alpha: 0.14)
        : selected
            ? accent.withValues(alpha: 0.18)
            : theme.cardColor;
    final border = matched
        ? AppTheme.successColor
        : selected
            ? accent
            : accent.withValues(alpha: 0.35);
    final fg = matched ? AppTheme.successColor : accent;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: border,
          width: matched || selected ? 2 : 1.2,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.titleSmall?.copyWith(
                color: matched ? AppTheme.successColor : theme.colorScheme.onSurface,
                fontWeight: FontWeight.w800,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _HudPill extends StatelessWidget {
  const _HudPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
