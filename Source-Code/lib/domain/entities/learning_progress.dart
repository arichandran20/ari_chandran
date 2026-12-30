import 'quiz_question.dart';

class LearningProgress {
  const LearningProgress({
    this.savedIds = const <String>{},
    this.masteredIds = const <String>{},
    this.studiedIds = const <String>{},
    this.recentIds = const <String>[],
    this.recentSearches = const <String>[],
    this.quizHistory = const <QuizResult>[],
    this.streakDays = 0,
    this.lastStudyDateIso,
    this.dailyStudiedCount = 0,
  });

  final Set<String> savedIds;
  final Set<String> masteredIds;
  final Set<String> studiedIds;
  final List<String> recentIds;
  final List<String> recentSearches;
  final List<QuizResult> quizHistory;
  final int streakDays;
  final String? lastStudyDateIso;
  final int dailyStudiedCount;

  LearningProgress copyWith({
    Set<String>? savedIds,
    Set<String>? masteredIds,
    Set<String>? studiedIds,
    List<String>? recentIds,
    List<String>? recentSearches,
    List<QuizResult>? quizHistory,
    int? streakDays,
    String? lastStudyDateIso,
    int? dailyStudiedCount,
  }) {
    return LearningProgress(
      savedIds: savedIds ?? this.savedIds,
      masteredIds: masteredIds ?? this.masteredIds,
      studiedIds: studiedIds ?? this.studiedIds,
      recentIds: recentIds ?? this.recentIds,
      recentSearches: recentSearches ?? this.recentSearches,
      quizHistory: quizHistory ?? this.quizHistory,
      streakDays: streakDays ?? this.streakDays,
      lastStudyDateIso: lastStudyDateIso ?? this.lastStudyDateIso,
      dailyStudiedCount: dailyStudiedCount ?? this.dailyStudiedCount,
    );
  }

  Map<String, dynamic> toJson() => {
        'savedIds': savedIds.toList(),
        'masteredIds': masteredIds.toList(),
        'studiedIds': studiedIds.toList(),
        'recentIds': recentIds,
        'recentSearches': recentSearches,
        'quizHistory': quizHistory.map((item) => item.toJson()).toList(),
        'streakDays': streakDays,
        'lastStudyDateIso': lastStudyDateIso,
        'dailyStudiedCount': dailyStudiedCount,
      };

  factory LearningProgress.fromJson(Map<String, dynamic> json) {
    final rawQuiz = json['quizHistory'];
    final quizList = rawQuiz is List
        ? rawQuiz
            .whereType<Map>()
            .map((e) => QuizResult.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <QuizResult>[];

    return LearningProgress(
      savedIds: _readStringSet(json['savedIds']),
      masteredIds: _readStringSet(json['masteredIds']),
      studiedIds: _readStringSet(json['studiedIds']),
      recentIds: _readStringList(json['recentIds']),
      recentSearches: _readStringList(json['recentSearches']),
      quizHistory: quizList,
      streakDays: (json['streakDays'] as num?)?.toInt() ?? 0,
      lastStudyDateIso: json['lastStudyDateIso'] as String?,
      dailyStudiedCount: (json['dailyStudiedCount'] as num?)?.toInt() ?? 0,
    );
  }

  static Set<String> _readStringSet(dynamic value) {
    if (value is List) {
      return value.whereType<String>().toSet();
    }
    return <String>{};
  }

  static List<String> _readStringList(dynamic value) {
    if (value is List) {
      return value.whereType<String>().toList();
    }
    return <String>[];
  }
}
