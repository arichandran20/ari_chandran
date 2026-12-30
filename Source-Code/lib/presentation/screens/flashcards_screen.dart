import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/opposite_pair.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/flip_flashcard.dart';
import '../widgets/oppora_scope.dart';

enum _DeckSource { all, saved, needsPractice }

class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  _DeckSource _source = _DeckSource.all;
  String? _selectedCategory;
  bool _isFlipped = false;
  bool _isComplete = false;
  bool _deckLoaded = false;
  int _currentIndex = 0;
  int _sessionMastered = 0;
  int _sessionReview = 0;
  List<OppositePair> _deck = const [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_deckLoaded) {
      _deckLoaded = true;
      _rebuildDeck(shuffle: false);
    }
  }

  void _rebuildDeck({bool shuffle = false}) {
    final controller = OpporaScope.of(context);
    final nextDeck = controller.buildFlashcardDeck(
      category: _selectedCategory,
      savedOnly: _source == _DeckSource.saved,
      needsPracticeOnly: _source == _DeckSource.needsPractice,
      shuffle: shuffle,
    );
    setState(() {
      _deck = nextDeck;
      _currentIndex = 0;
      _isFlipped = false;
      _isComplete = false;
      _sessionMastered = 0;
      _sessionReview = 0;
    });
  }

  void _goToPrevious() {
    if (_deck.isEmpty || _currentIndex == 0) return;
    setState(() {
      _currentIndex -= 1;
      _isFlipped = false;
    });
  }

  void _goToNext() {
    if (_deck.isEmpty) return;
    if (_currentIndex + 1 >= _deck.length) {
      setState(() {
        _isComplete = true;
        _isFlipped = false;
      });
    } else {
      setState(() {
        _currentIndex += 1;
        _isFlipped = false;
      });
    }
  }

  void _rateCard(bool gotIt) {
    if (_deck.isEmpty) return;
    final controller = OpporaScope.of(context);
    final current = _deck[_currentIndex];
    if (gotIt) {
      controller.setMastered(current.id, true);
      _sessionMastered += 1;
    } else {
      controller.markStudied(current.id);
      _sessionReview += 1;
    }

    if (_currentIndex + 1 >= _deck.length) {
      setState(() {
        _isComplete = true;
        _isFlipped = false;
      });
    } else {
      setState(() {
        _currentIndex += 1;
        _isFlipped = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = OpporaScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: Responsive.pagePadding(context),
        child: ResponsiveContainer(
          maxWidth: AppConstants.maxReadingWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Flashcards', style: theme.textTheme.headlineMedium),
                        Text(
                          'Tap to reveal, then mark what you know',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: _deck.length > 1
                        ? () => _rebuildDeck(shuffle: true)
                        : null,
                    icon: const Icon(Icons.shuffle_rounded, size: 18),
                    label: const Text('Shuffle'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              SegmentedButton<_DeckSource>(
                segments: const [
                  ButtonSegment(value: _DeckSource.all, label: Text('All')),
                  ButtonSegment(value: _DeckSource.saved, label: Text('Saved')),
                  ButtonSegment(
                    value: _DeckSource.needsPractice,
                    label: Text('Practice'),
                  ),
                ],
                selected: {_source},
                onSelectionChanged: (selection) {
                  _source = selection.first;
                  _rebuildDeck();
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              CategoryChipBar(
                categories: controller.categories,
                selectedCategory: _selectedCategory,
                onSelected: (category) {
                  _selectedCategory = category;
                  _rebuildDeck();
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: _deck.isEmpty
                    ? EmptyStateView(
                        icon: Icons.style_outlined,
                        title: _source == _DeckSource.saved
                            ? 'No saved flashcards yet'
                            : 'Deck is empty',
                        message: _source == _DeckSource.saved
                            ? 'Bookmark word pairs while browsing so you can review them here anytime.'
                            : 'Try choosing another category or switching back to All cards.',
                        actionLabel: 'Show all cards',
                        onAction: () {
                          _source = _DeckSource.all;
                          _selectedCategory = null;
                          _rebuildDeck();
                        },
                      )
                    : _isComplete
                        ? _SessionCompleteView(
                            total: _deck.length,
                            mastered: _sessionMastered,
                            review: _sessionReview,
                            onRestart: () => _rebuildDeck(shuffle: false),
                            onShuffle: () => _rebuildDeck(shuffle: true),
                          )
                        : LayoutBuilder(
                            builder: (context, deckConstraints) {
                              final controls = Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Primary navigation controls: Previous • Flip • Next
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                            ),
                                          ),
                                          onPressed: _currentIndex > 0
                                              ? _goToPrevious
                                              : null,
                                          icon: const Icon(
                                            Icons.arrow_back_rounded,
                                            size: 16,
                                          ),
                                          label: const Text(
                                            'Previous',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Expanded(
                                        child: FilledButton.tonalIcon(
                                          style: FilledButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                            ),
                                          ),
                                          onPressed: () => setState(
                                            () => _isFlipped = !_isFlipped,
                                          ),
                                          icon: const Icon(
                                            Icons.flip_rounded,
                                            size: 16,
                                          ),
                                          label: Text(
                                            _isFlipped ? 'Front' : 'Flip',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Expanded(
                                        child: FilledButton.icon(
                                          style: FilledButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                            ),
                                          ),
                                          onPressed: _goToNext,
                                          icon: const Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 16,
                                          ),
                                          label: const Text(
                                            'Next',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  // Self-assessment mastery buttons
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () => _rateCard(false),
                                          icon: const Icon(
                                            Icons.replay_rounded,
                                            size: 18,
                                          ),
                                          label: const Text(
                                            'Still Learning',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: FilledButton.icon(
                                          onPressed: () => _rateCard(true),
                                          style: FilledButton.styleFrom(
                                            backgroundColor:
                                                AppTheme.successColor,
                                            foregroundColor: Colors.white,
                                          ),
                                          icon: const Icon(
                                            Icons.check_rounded,
                                            size: 18,
                                          ),
                                          label: const Text(
                                            'Got It',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              );

                              final card = FlipFlashcard(
                                pair: _deck[_currentIndex],
                                isFlipped: _isFlipped,
                                isSaved:
                                    controller.isSaved(_deck[_currentIndex].id),
                                onFlip: () =>
                                    setState(() => _isFlipped = !_isFlipped),
                                onToggleSaved: () => controller
                                    .toggleSaved(_deck[_currentIndex].id),
                              );

                              final progressHeader = Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Card ${_currentIndex + 1} of ${_deck.length}',
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        '$_sessionMastered mastered',
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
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
                                      value: (_currentIndex + 1) / _deck.length,
                                      minHeight: 7,
                                      backgroundColor:
                                          colors.surfaceContainerHighest,
                                    ),
                                  ),
                                ],
                              );

                              if (deckConstraints.maxHeight < 260) {
                                return SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      progressHeader,
                                      const SizedBox(height: AppSpacing.sm),
                                      SizedBox(height: 220, child: card),
                                      const SizedBox(height: AppSpacing.sm),
                                      controls,
                                    ],
                                  ),
                                );
                              }

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  progressHeader,
                                  const SizedBox(height: AppSpacing.xs),
                                  Expanded(child: card),
                                  const SizedBox(height: AppSpacing.sm),
                                  controls,
                                ],
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SessionCompleteView extends StatelessWidget {
  const _SessionCompleteView({
    required this.total,
    required this.mastered,
    required this.review,
    required this.onRestart,
    required this.onShuffle,
  });

  final int total;
  final int mastered;
  final int review;
  final VoidCallback onRestart;
  final VoidCallback onShuffle;

  @override
  Widget build(BuildContext context) {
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
                  color: AppTheme.successColor.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.celebration_rounded,
                  size: 40,
                  color: AppTheme.successColor,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Deck Complete!',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'You reviewed all $total flashcards in this session.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _MiniResultPill(
                    label: 'Got It',
                    value: '$mastered',
                    color: AppTheme.successColor,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  _MiniResultPill(
                    label: 'Review',
                    value: '$review',
                    color: AppTheme.highlightAccent,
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
                    onPressed: onRestart,
                    icon: const Icon(Icons.restart_alt_rounded),
                    label: const Text('Practice again'),
                  ),
                  FilledButton.icon(
                    onPressed: onShuffle,
                    icon: const Icon(Icons.shuffle_rounded),
                    label: const Text('Shuffle & repeat'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniResultPill extends StatelessWidget {
  const _MiniResultPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
