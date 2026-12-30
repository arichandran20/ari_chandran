import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/services/tts_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../data/repositories/word_repository_impl.dart';
import '../widgets/highlighted_opposite_text.dart';
import '../widgets/oppora_scope.dart';

class DailyWordScreen extends StatefulWidget {
  const DailyWordScreen({super.key});

  @override
  State<DailyWordScreen> createState() => _DailyWordScreenState();
}

class _DailyWordScreenState extends State<DailyWordScreen> {
  final WordRepositoryImpl _wordRepo = WordRepositoryImpl();
  late DateTime _today;
  late DateTime _selectedDate;
  String? _selectedAnswer;
  String? _speakingKey;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _today = DateTime(now.year, now.month, now.day);
    _selectedDate = _today;
  }

  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _formatFullDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _weekdayShort(int weekday) {
    return switch (weekday) {
      DateTime.monday => 'M',
      DateTime.tuesday => 'T',
      DateTime.wednesday => 'W',
      DateTime.thursday => 'T',
      DateTime.friday => 'F',
      DateTime.saturday => 'S',
      _ => 'S',
    };
  }

  Future<void> _speak(String key, String text) async {
    setState(() => _speakingKey = key);
    final ok = await TtsService.instance.speak(text);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Pronunciation: "$text"')));
    }
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (mounted && _speakingKey == key) {
      setState(() => _speakingKey = null);
    }
  }

  void _selectDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (normalized.isAfter(_today)) return;
    setState(() {
      _selectedDate = normalized;
      _selectedAnswer = null;
      _speakingKey = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = OpporaScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final pair = _wordRepo.getDailyPair(_selectedDate);
    final isToday = _isSameDay(_selectedDate, _today);
    final isSaved = controller.isSaved(pair.id);
    final isMastered = controller.isMastered(pair.id);

    // Build previous 21 days ending today for the calendar grid
    final calendarDays = List<DateTime>.generate(
      21,
      (i) => _today.subtract(Duration(days: 20 - i)),
    );

    final options = [pair.word, pair.opposite];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Word'),
        actions: [
          IconButton(
            tooltip: 'Listen to both words',
            onPressed: () => _speak(
              'both',
              '${pair.word}. Opposite: ${pair.opposite}.',
            ),
            icon: Icon(
              _speakingKey == 'both'
                  ? Icons.graphic_eq_rounded
                  : Icons.volume_up_rounded,
            ),
          ),
          IconButton(
            tooltip: isSaved ? 'Remove bookmark' : 'Save pair',
            onPressed: () => controller.toggleSaved(pair.id),
            icon: Icon(
              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: isSaved ? AppTheme.highlightAccent : null,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: Responsive.pagePadding(context),
          children: [
            ResponsiveContainer(
              maxWidth: AppConstants.maxReadingWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Date Banner
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: (isToday
                                  ? const Color(0xFF6D28D9)
                                  : AppTheme.oppositeAccent)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          isToday ? 'TODAY’S PAIR' : 'ARCHIVE PAIR',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isToday
                                ? const Color(0xFF6D28D9)
                                : AppTheme.oppositeAccent,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        _formatFullDate(_selectedDate),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Hero Pair Card
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF4C1D95),
                          Color(0xFF7C3AED),
                          AppTheme.oppositeAccent,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${pair.category} • ${pair.partOfSpeech} • ${pair.difficulty.label}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pair.word,
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    pair.wordPhonetic,
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.85),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.swap_horiz_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    pair.opposite,
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    pair.oppositePhonetic,
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.85),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            FilledButton.tonalIcon(
                              onPressed: () => _speak('word', pair.word),
                              style: FilledButton.styleFrom(
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.22),
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.volume_up_rounded, size: 18),
                              label: Text(pair.word),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: () => _speak('opp', pair.opposite),
                              style: FilledButton.styleFrom(
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.22),
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.volume_up_rounded, size: 18),
                              label: Text(pair.opposite),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Meanings & Examples
                  _MeaningExampleCard(
                    label: 'WORD',
                    term: pair.word,
                    oppositeTerm: pair.opposite,
                    phonetic: pair.wordPhonetic,
                    meaning: pair.wordDefinition,
                    example: pair.wordExample,
                    accent: colors.primary,
                    onSpeak: () => _speak('w_ex', pair.wordExample),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _MeaningExampleCard(
                    label: 'OPPOSITE',
                    term: pair.opposite,
                    oppositeTerm: pair.word,
                    phonetic: pair.oppositePhonetic,
                    meaning: pair.oppositeDefinition,
                    example: pair.oppositeExample,
                    accent: AppTheme.oppositeAccent,
                    onSpeak: () => _speak('o_ex', pair.oppositeExample),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Daily Learning Challenge
                  Card(
                    color: AppTheme.highlightAccent.withValues(alpha: 0.08),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      side: BorderSide(
                        color: AppTheme.highlightAccent.withValues(alpha: 0.35),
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
                                Icons.bolt_rounded,
                                color: AppTheme.highlightAccent,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Daily Learning Challenge',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Choose the word that fits naturally in the blank:',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            pair.contextSentence,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              for (int i = 0; i < options.length; i++) ...[
                                Expanded(
                                  child: _ChallengeOptionButton(
                                    label: options[i],
                                    isSelected: _selectedAnswer == options[i],
                                    isCorrect: options[i].toLowerCase() ==
                                        pair.contextAnswer.toLowerCase(),
                                    showResult: _selectedAnswer != null,
                                    onTap: () {
                                      setState(
                                        () => _selectedAnswer = options[i],
                                      );
                                      if (options[i].toLowerCase() ==
                                          pair.contextAnswer.toLowerCase()) {
                                        controller.setMastered(pair.id, true);
                                      } else {
                                        controller.markStudied(pair.id);
                                      }
                                    },
                                  ),
                                ),
                                if (i == 0) const SizedBox(width: AppSpacing.sm),
                              ],
                            ],
                          ),
                          if (_selectedAnswer != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              _selectedAnswer!.toLowerCase() ==
                                      pair.contextAnswer.toLowerCase()
                                  ? 'Correct! ${pair.usageTip}'
                                  : 'Nice try — "${pair.contextAnswer}" fits best here. ${pair.usageTip}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: _selectedAnswer!.toLowerCase() ==
                                        pair.contextAnswer.toLowerCase()
                                    ? AppTheme.successColor
                                    : colors.error,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Calendar of Previous Words (last 21 days)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_month_rounded,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Calendar of Previous Words',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              if (!isToday)
                                TextButton(
                                  onPressed: () => _selectDate(_today),
                                  child: const Text('Today'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Tap any date to revisit that day’s opposite pair',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: calendarDays.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 7,
                              crossAxisSpacing: 6,
                              mainAxisSpacing: 6,
                              childAspectRatio: 0.92,
                            ),
                            itemBuilder: (context, index) {
                              final date = calendarDays[index];
                              final dayPair = _wordRepo.getDailyPair(date);
                              final selected = _isSameDay(date, _selectedDate);
                              final today = _isSameDay(date, _today);
                              final mastered = controller.isMastered(dayPair.id);

                              return InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => _selectDate(date),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? const Color(0xFF6D28D9)
                                        : mastered
                                            ? AppTheme.successColor
                                                .withValues(alpha: 0.14)
                                            : today
                                                ? colors.primaryContainer
                                                : colors.surfaceContainerHighest
                                                    .withValues(alpha: 0.5),
                                    borderRadius: BorderRadius.circular(12),
                                    border: today && !selected
                                        ? Border.all(
                                            color: const Color(0xFF6D28D9),
                                            width: 1.5,
                                          )
                                        : null,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        _weekdayShort(date.weekday),
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: selected
                                              ? Colors.white70
                                              : colors.onSurfaceVariant,
                                        ),
                                      ),
                                      Text(
                                        '${date.day}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: selected
                                              ? Colors.white
                                              : colors.onSurface,
                                        ),
                                      ),
                                      if (mastered)
                                        Icon(
                                          Icons.circle,
                                          size: 6,
                                          color: selected
                                              ? Colors.white
                                              : AppTheme.successColor,
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  FilledButton.icon(
                    onPressed: () => controller.toggleMastered(pair.id),
                    style: isMastered
                        ? FilledButton.styleFrom(
                            backgroundColor: AppTheme.successColor,
                            foregroundColor: Colors.white,
                          )
                        : null,
                    icon: Icon(
                      isMastered
                          ? Icons.verified_rounded
                          : Icons.check_circle_outline_rounded,
                    ),
                    label: Text(
                      isMastered ? 'Mastered Today’s Pair' : 'Mark as Mastered',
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

class _MeaningExampleCard extends StatelessWidget {
  const _MeaningExampleCard({
    required this.label,
    required this.term,
    required this.oppositeTerm,
    required this.phonetic,
    required this.meaning,
    required this.example,
    required this.accent,
    required this.onSpeak,
  });

  final String label;
  final String term;
  final String oppositeTerm;
  final String phonetic;
  final String meaning;
  final String example;
  final Color accent;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '$label • $term',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  phonetic,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Read example aloud',
                  visualDensity: VisualDensity.compact,
                  onPressed: onSpeak,
                  icon: Icon(Icons.volume_up_outlined, color: accent, size: 18),
                ),
              ],
            ),
            Text(meaning, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 6),
            HighlightedOppositeText(
              text: '“$example”',
              word: label == 'WORD' ? term : oppositeTerm,
              opposite: label == 'WORD' ? oppositeTerm : term,
              style: theme.textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChallengeOptionButton extends StatelessWidget {
  const _ChallengeOptionButton({
    required this.label,
    required this.isSelected,
    required this.isCorrect,
    required this.showResult,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isCorrect;
  final bool showResult;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Color bg = Theme.of(context).cardColor;
    Color fg = colors.onSurface;
    Color border = colors.outlineVariant;

    if (showResult) {
      if (isCorrect) {
        bg = AppTheme.successColor.withValues(alpha: 0.14);
        fg = AppTheme.successColor;
        border = AppTheme.successColor;
      } else if (isSelected) {
        bg = colors.error.withValues(alpha: 0.12);
        fg = colors.error;
        border = colors.error;
      }
    }

    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        side: BorderSide(color: border, width: 1.4),
        minimumSize: const Size.fromHeight(46),
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}
