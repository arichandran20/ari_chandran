import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/opposite_pair.dart';
import '../controllers/oppora_controller.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/oppora_scope.dart';
import '../widgets/word_pair_card.dart';
import 'word_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applySuggestion(OpporaController controller, String term) {
    _searchController.value = TextEditingValue(
      text: term,
      selection: TextSelection.collapsed(offset: term.length),
    );
    controller.setSearchQuery(term);
    controller.addRecentSearch(term);
  }

  void _openDetail(
    BuildContext context,
    OpporaController controller,
    OppositePair pair,
    List<OppositePair> sequence,
  ) {
    if (controller.searchQuery.trim().isNotEmpty) {
      controller.addRecentSearch(controller.searchQuery.trim());
    } else {
      controller.addRecentSearch(pair.word);
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WordDetailScreen(
          initialPair: pair,
          pairSequence: sequence,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = OpporaScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final query = controller.searchQuery;
    final hasQuery = query.trim().isNotEmpty;
    final pairs = controller.filteredPairs;
    final suggestions = controller.getSearchSuggestions(query);
    final recentSearches = controller.recentSearches;
    final columns = Responsive.gridColumns(context, max: 3);

    if (_searchController.text != query) {
      _searchController.value = TextEditingValue(
        text: query,
        selection: TextSelection.collapsed(offset: query.length),
      );
    }

    return SafeArea(
      child: Padding(
        padding: Responsive.pagePadding(context),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Smart Search',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 2),
              Text(
                'Instantly see opposites, definitions, and real-life examples',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Search bar
              TextField(
                controller: _searchController,
                onChanged: controller.setSearchQuery,
                onSubmitted: (value) => controller.addRecentSearch(value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search e.g. calm, ancient, borrow, logical…',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            controller.setSearchQuery('');
                          },
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              // Recent searches (shown when search bar is empty)
              if (!hasQuery && recentSearches.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(
                      Icons.history_rounded,
                      size: 16,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Recent searches',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: controller.clearRecentSearches,
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Text('Clear all'),
                    ),
                  ],
                ),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: recentSearches.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.xs),
                    itemBuilder: (context, index) {
                      final item = recentSearches[index];
                      return InputChip(
                        avatar: const Icon(Icons.history_rounded, size: 15),
                        label: Text(item),
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _applySuggestion(controller, item),
                        onDeleted: () => controller.removeRecentSearch(item),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],

              // Search suggestions strip (live when typing, popular when idle)
              if (suggestions.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(
                      hasQuery
                          ? Icons.auto_awesome_rounded
                          : Icons.trending_up_rounded,
                      size: 15,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      hasQuery ? 'Suggestions' : 'Popular searches',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: suggestions.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.xs),
                    itemBuilder: (context, index) {
                      final suggestion = suggestions[index];
                      return ActionChip(
                        avatar: Icon(
                          hasQuery ? Icons.search_rounded : Icons.bolt_rounded,
                          size: 14,
                          color: colors.primary,
                        ),
                        label: Text(suggestion),
                        visualDensity: VisualDensity.compact,
                        onPressed: () =>
                            _applySuggestion(controller, suggestion),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],

              // Category & difficulty filters
              CategoryChipBar(
                categories: controller.categories,
                selectedCategory: controller.selectedCategory,
                onSelected: controller.setSelectedCategory,
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final difficulty in WordDifficulty.values)
                    ChoiceChip(
                      label: Text(difficulty.label),
                      selected: controller.selectedDifficulty == difficulty,
                      onSelected: (selected) => controller.setSelectedDifficulty(
                        selected ? difficulty : null,
                      ),
                    ),
                  if (controller.selectedCategory != null ||
                      controller.selectedDifficulty != null ||
                      hasQuery)
                    TextButton.icon(
                      onPressed: () {
                        _searchController.clear();
                        controller.clearExploreFilters();
                      },
                      icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                      label: const Text('Reset'),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${pairs.length} ${pairs.length == 1 ? 'result' : 'results'}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              // Results
              Expanded(
                child: pairs.isEmpty
                    ? EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: 'No matching word pairs',
                        message:
                            'Try a suggestion above or clear your filters to browse all opposite words.',
                        actionLabel: 'Show all pairs',
                        onAction: () {
                          _searchController.clear();
                          controller.clearExploreFilters();
                        },
                      )
                    : hasQuery
                        ? ListView.separated(
                            itemCount: pairs.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (context, index) {
                              final pair = pairs[index];
                              return _InstantResultCard(
                                pair: pair,
                                query: query,
                                isSaved: controller.isSaved(pair.id),
                                isMastered: controller.isMastered(pair.id),
                                onTap: () => _openDetail(
                                  context,
                                  controller,
                                  pair,
                                  pairs,
                                ),
                                onToggleSaved: () =>
                                    controller.toggleSaved(pair.id),
                              );
                            },
                          )
                        : columns == 1
                            ? ListView.separated(
                                itemCount: pairs.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: AppSpacing.sm),
                                itemBuilder: (context, index) {
                                  final pair = pairs[index];
                                  return WordPairCard(
                                    pair: pair,
                                    isSaved: controller.isSaved(pair.id),
                                    isMastered: controller.isMastered(pair.id),
                                    onTap: () => _openDetail(
                                      context,
                                      controller,
                                      pair,
                                      pairs,
                                    ),
                                    onToggleSaved: () =>
                                        controller.toggleSaved(pair.id),
                                  );
                                },
                              )
                            : GridView.builder(
                                itemCount: pairs.length,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  crossAxisSpacing: AppSpacing.sm,
                                  mainAxisSpacing: AppSpacing.sm,
                                  mainAxisExtent: 176,
                                ),
                                itemBuilder: (context, index) {
                                  final pair = pairs[index];
                                  return WordPairCard(
                                    pair: pair,
                                    isSaved: controller.isSaved(pair.id),
                                    isMastered: controller.isMastered(pair.id),
                                    onTap: () => _openDetail(
                                      context,
                                      controller,
                                      pair,
                                      pairs,
                                    ),
                                    onToggleSaved: () =>
                                        controller.toggleSaved(pair.id),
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

class _InstantResultCard extends StatelessWidget {
  const _InstantResultCard({
    required this.pair,
    required this.query,
    required this.isSaved,
    required this.isMastered,
    required this.onTap,
    required this.onToggleSaved,
  });

  final OppositePair pair;
  final String query;
  final bool isSaved;
  final bool isMastered;
  final VoidCallback onTap;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: colors.primary.withValues(alpha: 0.25)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header tags + bookmark
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${pair.category} • ${pair.partOfSpeech}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (isMastered)
                          const Icon(
                            Icons.verified_rounded,
                            size: 16,
                            color: AppTheme.successColor,
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isSaved ? 'Remove bookmark' : 'Save pair',
                    visualDensity: VisualDensity.compact,
                    onPressed: onToggleSaved,
                    icon: Icon(
                      isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: isSaved
                          ? AppTheme.highlightAccent
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),

              // Word ↔ Opposite headline
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pair.word,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          pair.wordPhonetic,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.swap_horiz_rounded, size: 16),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          pair.opposite,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: AppTheme.oppositeAccent,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          pair.oppositePhonetic,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),

              // Inline Definitions & Examples
              _MiniDefinitionBlock(
                term: pair.word,
                definition: pair.wordDefinition,
                example: pair.wordExample,
                accent: colors.primary,
              ),
              const SizedBox(height: AppSpacing.xs),
              _MiniDefinitionBlock(
                term: pair.opposite,
                definition: pair.oppositeDefinition,
                example: pair.oppositeExample,
                accent: AppTheme.oppositeAccent,
              ),
              const SizedBox(height: AppSpacing.xs),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Tap for usage tip & context quiz →',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniDefinitionBlock extends StatelessWidget {
  const _MiniDefinitionBlock({
    required this.term,
    required this.definition,
    required this.example,
    required this.accent,
  });

  final String term;
  final String definition;
  final String example;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border(left: BorderSide(color: accent, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              style: theme.textTheme.bodySmall,
              children: [
                TextSpan(
                  text: '$term: ',
                  style: TextStyle(fontWeight: FontWeight.w800, color: accent),
                ),
                TextSpan(text: definition),
              ],
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '“$example”',
            style: theme.textTheme.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
