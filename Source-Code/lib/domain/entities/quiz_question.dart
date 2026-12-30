import 'opposite_pair.dart';

enum QuizMode {
  matchOpposite(
    title: 'Match Opposite',
    subtitle: 'Pick the correct antonym for each word',
  ),
  contextFill(
    title: 'Context Clues',
    subtitle: 'Choose the word that completes the sentence',
  );

  const QuizMode({required this.title, required this.subtitle});

  final String title;
  final String subtitle;
}

class QuizQuestion {
  const QuizQuestion({
    required this.pair,
    required this.mode,
    required this.prompt,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
    this.askForOpposite = true,
  });

  final OppositePair pair;
  final QuizMode mode;
  final String prompt;
  final List<String> options;
  final String correctAnswer;
  final String explanation;
  final bool askForOpposite;
}

class QuizAnswerRecord {
  const QuizAnswerRecord({
    required this.question,
    required this.selectedAnswer,
  });

  final QuizQuestion question;
  final String selectedAnswer;

  bool get isCorrect =>
      selectedAnswer.toLowerCase() == question.correctAnswer.toLowerCase();
}

class QuizResult {
  const QuizResult({
    required this.id,
    required this.mode,
    required this.score,
    required this.total,
    required this.completedAt,
    this.category,
  });

  final String id;
  final QuizMode mode;
  final int score;
  final int total;
  final DateTime completedAt;
  final String? category;

  double get accuracy => total == 0 ? 0 : score / total;
  int get percentage => (accuracy * 100).round();

  Map<String, dynamic> toJson() => {
        'id': id,
        'mode': mode.name,
        'score': score,
        'total': total,
        'completedAt': completedAt.toIso8601String(),
        'category': category,
      };

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    final modeName = json['mode'] as String?;
    final mode = QuizMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => QuizMode.matchOpposite,
    );
    return QuizResult(
      id: (json['id'] as String?) ?? DateTime.now().microsecondsSinceEpoch.toString(),
      mode: mode,
      score: (json['score'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      completedAt: DateTime.tryParse((json['completedAt'] as String?) ?? '') ??
          DateTime.now(),
      category: json['category'] as String?,
    );
  }
}
