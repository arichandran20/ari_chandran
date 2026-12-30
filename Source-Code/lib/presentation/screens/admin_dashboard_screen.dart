import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/opposite_pair.dart';
import '../../domain/entities/quiz_question.dart';
import '../controllers/oppora_controller.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/oppora_scope.dart';
import '../widgets/stat_metric_card.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = OpporaScope.of(context);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Dashboard'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(icon: Icon(Icons.analytics_outlined, size: 18), text: 'Stats'),
              Tab(icon: Icon(Icons.swap_horiz_rounded, size: 18), text: 'Words'),
              Tab(icon: Icon(Icons.folder_outlined, size: 18), text: 'Categories'),
              Tab(icon: Icon(Icons.quiz_outlined, size: 18), text: 'Quizzes'),
            ],
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: Responsive.pagePadding(context),
            child: ResponsiveContainer(
              maxWidth: AppConstants.maxContentWidth,
              child: TabBarView(
                children: [
                  _AdminStatsTab(controller: controller),
                  _AdminWordsTab(controller: controller),
                  _AdminCategoriesTab(controller: controller),
                  _AdminQuizzesTab(controller: controller),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── 1. User Statistics & Content Overview ─────────────────────────────────────

class _AdminStatsTab extends StatelessWidget {
  const _AdminStatsTab({required this.controller});

  final OpporaController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final allPairs = controller.allPairs;
    final categories = controller.categories;
    final progress = controller.progress;

    final beginnerCount =
        controller.pairsForDifficulty(WordDifficulty.beginner).length;
    final intermediateCount =
        controller.pairsForDifficulty(WordDifficulty.intermediate).length;
    final advancedCount =
        controller.pairsForDifficulty(WordDifficulty.advanced).length;

    return ListView(
      children: [
        Text('Platform & User Statistics', style: theme.textTheme.titleLarge),
        Text(
          'Live overview of OPPORA catalog content and learner activity',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 600;
            final cards = [
              StatMetricCard(
                label: 'Total Word Pairs',
                value: '${allPairs.length}',
                icon: Icons.swap_horiz_rounded,
                accentColor: const Color(0xFF6D28D9),
                caption: '${categories.length} categories',
              ),
              StatMetricCard(
                label: 'Words Studied',
                value: '${progress.studiedIds.length}',
                icon: Icons.menu_book_rounded,
                accentColor: AppTheme.oppositeAccent,
                caption: '${progress.masteredIds.length} mastered',
              ),
              StatMetricCard(
                label: 'Quizzes Taken',
                value: '${progress.quizHistory.length}',
                icon: Icons.quiz_rounded,
                accentColor: AppTheme.successColor,
                caption: progress.quizHistory.isEmpty
                    ? 'No scores yet'
                    : '${controller.averageQuizPercentage}% avg score',
              ),
              StatMetricCard(
                label: 'Saved Bookmarks',
                value: '${progress.savedIds.length}',
                icon: Icons.bookmark_rounded,
                accentColor: AppTheme.highlightAccent,
                caption: '${progress.streakDays}d active streak',
              ),
            ];

            if (isWide) {
              return Row(
                children: [
                  for (int i = 0; i < cards.length; i++) ...[
                    Expanded(child: cards[i]),
                    if (i < cards.length - 1)
                      const SizedBox(width: AppSpacing.sm),
                  ],
                ],
              );
            }
            return Column(
              children: [
                Row(
                  children: [
                    Expanded(child: cards[0]),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: cards[1]),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(child: cards[2]),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: cards[3]),
                  ],
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),

        // Difficulty distribution
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Difficulty Distribution',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _DistributionBar(
                  label: 'Beginner',
                  count: beginnerCount,
                  total: allPairs.length,
                  color: AppTheme.successColor,
                ),
                const SizedBox(height: AppSpacing.xs),
                _DistributionBar(
                  label: 'Intermediate',
                  count: intermediateCount,
                  total: allPairs.length,
                  color: AppTheme.oppositeAccent,
                ),
                const SizedBox(height: AppSpacing.xs),
                _DistributionBar(
                  label: 'Advanced',
                  count: advancedCount,
                  total: allPairs.length,
                  color: const Color(0xFF6D28D9),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Category breakdown
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Content by Category',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final category in categories) ...[
                  _DistributionBar(
                    label: category,
                    count: controller.pairsForCategory(category).length,
                    total: allPairs.isEmpty ? 1 : allPairs.length,
                    color: colors.primary,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Custom Quiz Bank summary
        Card(
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.library_add_check_outlined, color: colors.primary),
            ),
            title: const Text(
              'Custom Admin Quiz Questions',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: const Text(
              'Add, edit, or remove custom MCQ items in the Quizzes tab.',
            ),
            trailing: Chip(
              label: Text('${controller.customQuizQuestions.length} items'),
            ),
          ),
        ),
      ],
    );
  }
}

class _DistributionBar extends StatelessWidget {
  const _DistributionBar({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  final String label;
  final int count;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : (count / total).clamp(0.0, 1.0);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              '$count pairs',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            color: color,
            backgroundColor:
                Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
        ),
      ],
    );
  }
}

// ── 2. Opposite Words Management (Add / Edit / Delete) ───────────────────────

class _AdminWordsTab extends StatefulWidget {
  const _AdminWordsTab({required this.controller});

  final OpporaController controller;

  @override
  State<_AdminWordsTab> createState() => _AdminWordsTabState();
}

class _AdminWordsTabState extends State<_AdminWordsTab> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openWordEditor({OppositePair? existing}) {
    final formKey = GlobalKey<FormState>();
    final wordCtrl = TextEditingController(text: existing?.word ?? '');
    final oppCtrl = TextEditingController(text: existing?.opposite ?? '');
    final wordDefCtrl =
        TextEditingController(text: existing?.wordDefinition ?? '');
    final oppDefCtrl =
        TextEditingController(text: existing?.oppositeDefinition ?? '');
    final wordExCtrl = TextEditingController(text: existing?.wordExample ?? '');
    final oppExCtrl =
        TextEditingController(text: existing?.oppositeExample ?? '');
    final posCtrl =
        TextEditingController(text: existing?.partOfSpeech ?? 'Adjective');
    final tipCtrl = TextEditingController(text: existing?.usageTip ?? '');

    final availableCategories = widget.controller.categories;
    var selectedCategory = existing?.category ??
        (availableCategories.isNotEmpty ? availableCategories.first : 'Daily Life');
    if (!availableCategories.contains(selectedCategory) &&
        availableCategories.isNotEmpty) {
      selectedCategory = availableCategories.first;
    }
    var selectedDifficulty = existing?.difficulty ?? WordDifficulty.beginner;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xs,
                AppSpacing.lg,
                MediaQuery.viewInsetsOf(sheetContext).bottom + AppSpacing.lg,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        existing == null
                            ? 'Add Opposite Word Pair'
                            : 'Edit Opposite Word Pair',
                        style: Theme.of(sheetContext).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: wordCtrl,
                              validator: _requiredValidator,
                              decoration: const InputDecoration(
                                labelText: 'Original word',
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: TextFormField(
                              controller: oppCtrl,
                              validator: _requiredValidator,
                              decoration: const InputDecoration(
                                labelText: 'Opposite word',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: wordDefCtrl,
                        validator: _requiredValidator,
                        decoration: const InputDecoration(
                          labelText: 'Word meaning',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: oppDefCtrl,
                        validator: _requiredValidator,
                        decoration: const InputDecoration(
                          labelText: 'Opposite meaning',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: wordExCtrl,
                        validator: _requiredValidator,
                        decoration: const InputDecoration(
                          labelText: 'Word example sentence',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: oppExCtrl,
                        validator: _requiredValidator,
                        decoration: const InputDecoration(
                          labelText: 'Opposite example sentence',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: availableCategories.contains(selectedCategory)
                                  ? selectedCategory
                                  : null,
                              decoration: const InputDecoration(
                                labelText: 'Category',
                              ),
                              items: [
                                for (final c in availableCategories)
                                  DropdownMenuItem(value: c, child: Text(c)),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setSheetState(() => selectedCategory = value);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: DropdownButtonFormField<WordDifficulty>(
                              initialValue: selectedDifficulty,
                              decoration: const InputDecoration(
                                labelText: 'Difficulty',
                              ),
                              items: [
                                for (final d in WordDifficulty.values)
                                  DropdownMenuItem(
                                    value: d,
                                    child: Text(d.label),
                                  ),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setSheetState(
                                      () => selectedDifficulty = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: posCtrl,
                        validator: _requiredValidator,
                        decoration: const InputDecoration(
                          labelText: 'Word type (e.g. Adjective, Verb)',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: tipCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Usage tip (optional)',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FilledButton.icon(
                        onPressed: () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final w = wordCtrl.text.trim();
                          final o = oppCtrl.text.trim();
                          final pair = OppositePair(
                            id: existing?.id ??
                                'admin_${DateTime.now().microsecondsSinceEpoch}',
                            word: w,
                            wordPhonetic:
                                existing?.wordPhonetic ?? '/${w.toLowerCase()}/',
                            wordDefinition: wordDefCtrl.text.trim(),
                            wordExample: wordExCtrl.text.trim(),
                            opposite: o,
                            oppositePhonetic: existing?.oppositePhonetic ??
                                '/${o.toLowerCase()}/',
                            oppositeDefinition: oppDefCtrl.text.trim(),
                            oppositeExample: oppExCtrl.text.trim(),
                            partOfSpeech: posCtrl.text.trim(),
                            category: selectedCategory,
                            difficulty: selectedDifficulty,
                            usageTip: tipCtrl.text.trim().isEmpty
                                ? 'Compare "$w" and "$o" carefully in context.'
                                : tipCtrl.text.trim(),
                            contextSentence: existing?.contextSentence ??
                                'Choose the word that means the opposite of $o: _____.',
                            contextAnswer: existing?.contextAnswer ?? w,
                          );
                          if (existing == null) {
                            await widget.controller.adminAddPair(pair);
                          } else {
                            await widget.controller.adminUpdatePair(pair);
                          }
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                        },
                        icon: const Icon(Icons.save_rounded),
                        label: Text(
                          existing == null ? 'Add Word Pair' : 'Save Changes',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      wordCtrl.dispose();
      oppCtrl.dispose();
      wordDefCtrl.dispose();
      oppDefCtrl.dispose();
      wordExCtrl.dispose();
      oppExCtrl.dispose();
      posCtrl.dispose();
      tipCtrl.dispose();
    });
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final pairs = widget.controller.allPairs
        .where((p) => p.matchesQuery(_query))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Filter words, meanings, categories…',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            FilledButton.icon(
              onPressed: () => _openWordEditor(),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Pair'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: pairs.isEmpty
              ? const EmptyStateView(
                  icon: Icons.search_off_rounded,
                  title: 'No matching pairs',
                  message: 'Adjust your filter or add a new opposite-word pair.',
                )
              : ListView.separated(
                  itemCount: pairs.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.xs),
                  itemBuilder: (context, index) {
                    final pair = pairs[index];
                    return Card(
                      child: ListTile(
                        title: Text(
                          '${pair.word} ↔ ${pair.opposite}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          '${pair.category} • ${pair.difficulty.label} • ${pair.partOfSpeech}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit pair',
                              onPressed: () => _openWordEditor(existing: pair),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Delete pair',
                              onPressed: () async {
                                final ok = await _confirmDelete(
                                  context,
                                  'Delete "${pair.word} ↔ ${pair.opposite}"?',
                                );
                                if (ok) {
                                  await widget.controller
                                      .adminDeletePair(pair.id);
                                }
                              },
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ── 3. Categories Management (Add / Rename / Delete) ─────────────────────────

class _AdminCategoriesTab extends StatelessWidget {
  const _AdminCategoriesTab({required this.controller});

  final OpporaController controller;

  void _openCategoryDialog(BuildContext context, {String? existing}) {
    final textCtrl = TextEditingController(text: existing ?? '');
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(existing == null ? 'Add Category' : 'Rename Category'),
        content: TextField(
          controller: textCtrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Category name',
            hintText: 'e.g. Travel, Technology',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final value = textCtrl.text.trim();
              if (value.isNotEmpty) {
                if (existing == null) {
                  controller.adminAddCategory(value);
                } else {
                  await controller.adminRenameCategory(existing, value);
                }
              }
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
            },
            child: Text(existing == null ? 'Add' : 'Rename'),
          ),
        ],
      ),
    ).whenComplete(textCtrl.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final categories = controller.categories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${categories.length} Categories',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
            FilledButton.icon(
              onPressed: () => _openCategoryDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Category'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: ListView.separated(
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
            itemBuilder: (context, index) {
              final category = categories[index];
              final count = controller.pairsForCategory(category).length;
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                    child: Icon(
                      Icons.folder_outlined,
                      color: Theme.of(context).colorScheme.primary,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    category,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text('$count opposite pairs'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Rename category',
                        onPressed: () =>
                            _openCategoryDialog(context, existing: category),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: 'Delete category',
                        onPressed: () async {
                          final ok = await _confirmDelete(
                            context,
                            'Delete "$category" and its $count word pair(s)?',
                          );
                          if (ok) {
                            await controller.adminDeleteCategory(category);
                          }
                        },
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── 4. Custom Quiz Questions CRUD ────────────────────────────────────────────

class _AdminQuizzesTab extends StatelessWidget {
  const _AdminQuizzesTab({required this.controller});

  final OpporaController controller;

  void _openQuizEditor(
    BuildContext context, {
    QuizQuestion? existing,
    int? index,
  }) {
    final formKey = GlobalKey<FormState>();
    final promptCtrl = TextEditingController(text: existing?.prompt ?? '');
    final optACtrl =
        TextEditingController(text: existing?.options.elementAtOrNull(0) ?? '');
    final optBCtrl =
        TextEditingController(text: existing?.options.elementAtOrNull(1) ?? '');
    final optCCtrl =
        TextEditingController(text: existing?.options.elementAtOrNull(2) ?? '');
    final optDCtrl =
        TextEditingController(text: existing?.options.elementAtOrNull(3) ?? '');
    final correctCtrl =
        TextEditingController(text: existing?.correctAnswer ?? '');
    final explainCtrl =
        TextEditingController(text: existing?.explanation ?? '');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            MediaQuery.viewInsetsOf(sheetContext).bottom + AppSpacing.lg,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    existing == null
                        ? 'Add Quiz Question'
                        : 'Edit Quiz Question',
                    style: Theme.of(sheetContext).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: promptCtrl,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                    decoration: const InputDecoration(
                      labelText: 'Question prompt / cue word',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: optACtrl,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                          decoration: const InputDecoration(labelText: 'Option A'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: TextFormField(
                          controller: optBCtrl,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                          decoration: const InputDecoration(labelText: 'Option B'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: optCCtrl,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                          decoration: const InputDecoration(labelText: 'Option C'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: TextFormField(
                          controller: optDCtrl,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                          decoration: const InputDecoration(labelText: 'Option D'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    controller: correctCtrl,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                    decoration: const InputDecoration(
                      labelText: 'Correct answer (matching one option)',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    controller: explainCtrl,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                    decoration: const InputDecoration(
                      labelText: 'Explanation shown after answering',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton.icon(
                    onPressed: () {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      final fallbackPair = controller.allPairs.first;
                      final question = QuizQuestion(
                        pair: existing?.pair ?? fallbackPair,
                        mode: QuizMode.matchOpposite,
                        prompt: promptCtrl.text.trim(),
                        options: [
                          optACtrl.text.trim(),
                          optBCtrl.text.trim(),
                          optCCtrl.text.trim(),
                          optDCtrl.text.trim(),
                        ],
                        correctAnswer: correctCtrl.text.trim(),
                        explanation: explainCtrl.text.trim(),
                      );
                      if (existing == null || index == null) {
                        controller.adminAddQuizQuestion(question);
                      } else {
                        controller.adminUpdateQuizQuestion(index, question);
                      }
                      Navigator.of(sheetContext).pop();
                    },
                    icon: const Icon(Icons.save_rounded),
                    label: Text(
                      existing == null ? 'Add Question' : 'Save Changes',
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ).whenComplete(() {
      promptCtrl.dispose();
      optACtrl.dispose();
      optBCtrl.dispose();
      optCCtrl.dispose();
      optDCtrl.dispose();
      correctCtrl.dispose();
      explainCtrl.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final questions = controller.customQuizQuestions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Custom Quiz Questions (${questions.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
            FilledButton.icon(
              onPressed: () => _openQuizEditor(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Question'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: questions.isEmpty
              ? EmptyStateView(
                  icon: Icons.quiz_outlined,
                  title: 'No custom questions yet',
                  message:
                      'Create custom MCQ opposite-word questions with explanations to expand the quiz bank.',
                  actionLabel: 'Add first question',
                  onAction: () => _openQuizEditor(context),
                )
              : ListView.separated(
                  itemCount: questions.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.xs),
                  itemBuilder: (context, index) {
                    final q = questions[index];
                    return Card(
                      child: ListTile(
                        title: Text(
                          q.prompt,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          'Answer: ${q.correctAnswer} • ${q.options.join(', ')}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit question',
                              onPressed: () => _openQuizEditor(
                                context,
                                existing: q,
                                index: index,
                              ),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Delete question',
                              onPressed: () async {
                                final ok = await _confirmDelete(
                                  context,
                                  'Delete question "${q.prompt}"?',
                                );
                                if (ok) {
                                  controller.adminDeleteQuizQuestion(index);
                                }
                              },
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

Future<bool> _confirmDelete(BuildContext context, String message) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Confirm Delete'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(dialogContext).colorScheme.error,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return result ?? false;
}
