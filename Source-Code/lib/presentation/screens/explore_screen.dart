import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/opposite_pair.dart';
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

  @override
  Widget build(BuildContext context) {
    final controller = OpporaScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final pairs = controller.filteredPairs;
    final columns = Responsive.gridColumns(context, max: 3);

    if (_searchController.text != controller.searchQuery) {
      _searchController.value = TextEditingValue(
        text: controller.searchQuery,
        selection: TextSelection.collapsed(offset: controller.searchQuery.length),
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
                'Search Opposites',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 2),
              Text(
                'Find pairs by word, meaning, or example sentence',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _searchController,
                onChanged: controller.setSearchQuery,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search e.g. calm, ancient, borrow, honest…',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: controller.searchQuery.isNotEmpty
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
                      controller.searchQuery.isNotEmpty)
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
                '${pairs.length} ${pairs.length == 1 ? 'pair' : 'pairs'} found',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: pairs.isEmpty
                    ? EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: 'No matching word pairs',
                        message:
                            'Try another keyword or clear your active filters to browse all opposite words.',
                        actionLabel: 'Show all pairs',
                        onAction: () {
                          _searchController.clear();
                          controller.clearExploreFilters();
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
                                onTap: () => _openDetail(context, pair, pairs),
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
                                onTap: () => _openDetail(context, pair, pairs),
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

  void _openDetail(
    BuildContext context,
    OppositePair pair,
    List<OppositePair> sequence,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WordDetailScreen(
          initialPair: pair,
          pairSequence: sequence,
        ),
      ),
    );
  }
}
