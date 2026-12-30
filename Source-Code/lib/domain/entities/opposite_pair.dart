enum WordDifficulty {
  beginner('Beginner'),
  intermediate('Intermediate'),
  advanced('Advanced');

  const WordDifficulty(this.label);

  final String label;
}

class OppositePair {
  const OppositePair({
    required this.id,
    required this.word,
    required this.wordPhonetic,
    required this.wordDefinition,
    required this.wordExample,
    required this.opposite,
    required this.oppositePhonetic,
    required this.oppositeDefinition,
    required this.oppositeExample,
    required this.partOfSpeech,
    required this.category,
    required this.difficulty,
    required this.usageTip,
    required this.contextSentence,
    required this.contextAnswer,
  });

  final String id;
  final String word;
  final String wordPhonetic;
  final String wordDefinition;
  final String wordExample;
  final String opposite;
  final String oppositePhonetic;
  final String oppositeDefinition;
  final String oppositeExample;
  final String partOfSpeech;
  final String category;
  final WordDifficulty difficulty;
  final String usageTip;

  /// Sentence containing `_____` where [contextAnswer] fits naturally.
  final String contextSentence;

  /// Either [word] or [opposite].
  final String contextAnswer;

  String get contextDistractor =>
      contextAnswer.toLowerCase() == word.toLowerCase() ? opposite : word;

  /// Easy contrast sentence using both opposite words together.
  String get contrastExample =>
      'Think of "$word" as the opposite of "$opposite": '
      'one is ${wordDefinition.toLowerCase().replaceAll('.', '')}, '
      'while the other is ${oppositeDefinition.toLowerCase().replaceAll('.', '')}.';

  /// At least three easy example sentences for every opposite-word pair.
  List<String> get easyExamples => [
        wordExample,
        oppositeExample,
        'Choose $word when it fits the moment, not $opposite, because they have opposite meanings.',
      ];

  /// Plain-English explanation of how to use the opposite pair.
  String get simpleUsageExplanation =>
      'Use "$word" when you mean ${wordDefinition.toLowerCase().replaceAll('.', '')}. '
      'Use "$opposite" when you mean the exact opposite. $usageTip';

  bool matchesQuery(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return true;
    return word.toLowerCase().contains(query) ||
        opposite.toLowerCase().contains(query) ||
        wordDefinition.toLowerCase().contains(query) ||
        oppositeDefinition.toLowerCase().contains(query) ||
        wordExample.toLowerCase().contains(query) ||
        oppositeExample.toLowerCase().contains(query) ||
        category.toLowerCase().contains(query) ||
        partOfSpeech.toLowerCase().contains(query);
  }
}
