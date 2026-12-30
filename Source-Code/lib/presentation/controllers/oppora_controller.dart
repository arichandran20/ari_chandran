import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../data/datasources/offline_hive_store.dart';
import '../../data/repositories/word_repository_impl.dart';
import '../../domain/entities/learning_progress.dart';
import '../../domain/entities/opposite_pair.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/entities/reminder_settings.dart';
import '../../domain/repositories/progress_repository.dart';
import '../../domain/repositories/word_repository.dart';

class OpporaController extends ChangeNotifier {
  OpporaController({
    required this._wordRepository,
    required this._progressRepository,
  });

  final WordRepository _wordRepository;
  final ProgressRepository _progressRepository;
  final Random _random = Random();

  LearningProgress _progress = const LearningProgress();
  ThemeMode _themeMode = ThemeMode.system;
  ReminderSettings _reminderSettings = const ReminderSettings();
  bool _hasCompletedOnboarding = false;
  bool _isInitialized = false;

  // Navigation tab index
  int _selectedTabIndex = 0;

  // Search / Explore filters
  String _searchQuery = '';
  String? _selectedCategory;
  WordDifficulty? _selectedDifficulty;

  // Admin custom categories & custom quiz questions
  final List<String> _extraCategories = <String>[];
  final List<QuizQuestion> _customQuizQuestions = <QuizQuestion>[];

  // Getters
  bool get isInitialized => _isInitialized;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  LearningProgress get progress => _progress;
  ThemeMode get themeMode => _themeMode;
  ReminderSettings get reminderSettings => _reminderSettings;
  int get selectedTabIndex => _selectedTabIndex;

  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  WordDifficulty? get selectedDifficulty => _selectedDifficulty;

  List<OppositePair> get allPairs => _wordRepository.getAllPairs();
  List<String> get categories {
    final seen = <String>{};
    final result = <String>[];
    for (final c in _wordRepository.getCategories()) {
      if (seen.add(c)) result.add(c);
    }
    for (final c in _extraCategories) {
      if (seen.add(c)) result.add(c);
    }
    return List.unmodifiable(result);
  }

  List<QuizQuestion> get customQuizQuestions =>
      List.unmodifiable(_customQuizQuestions);

  // ── Admin Content Management CRUD ────────────────────────────────────────
  Future<void> adminAddPair(OppositePair pair) async {
    final repo = _wordRepository;
    if (repo is WordRepositoryImpl) {
      repo.addPair(pair);
    }
    _extraCategories.removeWhere((c) => c == pair.category);
    notifyListeners();
    await OfflineHiveStore.instance.cacheWordCatalog(allPairs);
  }

  Future<void> adminUpdatePair(OppositePair updated) async {
    final repo = _wordRepository;
    if (repo is WordRepositoryImpl) {
      repo.updatePair(updated);
    }
    notifyListeners();
    await OfflineHiveStore.instance.cacheWordCatalog(allPairs);
  }

  Future<void> adminDeletePair(String pairId) async {
    final repo = _wordRepository;
    if (repo is WordRepositoryImpl) {
      repo.deletePair(pairId);
    }
    final nextSaved = Set<String>.from(_progress.savedIds)..remove(pairId);
    final nextMastered = Set<String>.from(_progress.masteredIds)
      ..remove(pairId);
    final nextStudied = Set<String>.from(_progress.studiedIds)..remove(pairId);
    _progress = _progress.copyWith(
      savedIds: nextSaved,
      masteredIds: nextMastered,
      studiedIds: nextStudied,
    );
    notifyListeners();
    await _progressRepository.saveProgress(_progress);
    await OfflineHiveStore.instance.cacheWordCatalog(allPairs);
  }

  void adminAddCategory(String name) {
    final cleaned = name.trim();
    if (cleaned.isEmpty) return;
    if (categories.any((c) => c.toLowerCase() == cleaned.toLowerCase())) return;
    _extraCategories.add(cleaned);
    notifyListeners();
  }

  Future<void> adminRenameCategory(String oldName, String newName) async {
    final cleaned = newName.trim();
    if (cleaned.isEmpty || cleaned == oldName) return;
    final repo = _wordRepository;
    if (repo is WordRepositoryImpl) {
      repo.renameCategory(oldName, cleaned);
    }
    final extraIndex = _extraCategories.indexOf(oldName);
    if (extraIndex != -1) {
      _extraCategories[extraIndex] = cleaned;
    }
    if (_selectedCategory == oldName) {
      _selectedCategory = cleaned;
    }
    notifyListeners();
    await OfflineHiveStore.instance.cacheWordCatalog(allPairs);
  }

  Future<void> adminDeleteCategory(String categoryName) async {
    final repo = _wordRepository;
    if (repo is WordRepositoryImpl) {
      repo.deleteCategory(categoryName);
    }
    _extraCategories.remove(categoryName);
    if (_selectedCategory == categoryName) {
      _selectedCategory = null;
    }
    notifyListeners();
    await OfflineHiveStore.instance.cacheWordCatalog(allPairs);
  }

  void adminAddQuizQuestion(QuizQuestion question) {
    _customQuizQuestions.insert(0, question);
    notifyListeners();
  }

  void adminUpdateQuizQuestion(int index, QuizQuestion question) {
    if (index < 0 || index >= _customQuizQuestions.length) return;
    _customQuizQuestions[index] = question;
    notifyListeners();
  }

  void adminDeleteQuizQuestion(int index) {
    if (index < 0 || index >= _customQuizQuestions.length) return;
    _customQuizQuestions.removeAt(index);
    notifyListeners();
  }

  OppositePair get dailyPair => _wordRepository.getDailyPair(DateTime.now());

  List<OppositePair> get filteredPairs => _wordRepository.searchPairs(
        query: _searchQuery,
        category: _selectedCategory,
        difficulty: _selectedDifficulty,
      );

  List<OppositePair> get savedPairs => allPairs
      .where((pair) => _progress.savedIds.contains(pair.id))
      .toList();

  List<OppositePair> get masteredPairs => allPairs
      .where((pair) => _progress.masteredIds.contains(pair.id))
      .toList();

  List<OppositePair> get recentPairs {
    final result = <OppositePair>[];
    for (final id in _progress.recentIds) {
      final pair = _wordRepository.getPairById(id);
      if (pair != null) result.add(pair);
    }
    return result;
  }

  List<OppositePair> pairsForCategory(String category) =>
      _wordRepository.searchPairs(category: category);

  int masteredCountForCategory(String category) => pairsForCategory(category)
      .where((pair) => _progress.masteredIds.contains(pair.id))
      .length;

  // ── Learning Levels (Beginner → Intermediate → Advanced) ─────────────────
  static const int intermediateRequiredMastered = 5;
  static const int intermediateRequiredQuizzes = 1;
  static const int advancedRequiredMastered = 10;
  static const int advancedRequiredQuizzes = 2;

  List<OppositePair> pairsForDifficulty(WordDifficulty difficulty) =>
      _wordRepository.searchPairs(difficulty: difficulty);

  int masteredCountForDifficulty(WordDifficulty difficulty) =>
      pairsForDifficulty(difficulty)
          .where((pair) => _progress.masteredIds.contains(pair.id))
          .length;

  bool isLevelUnlocked(WordDifficulty difficulty) {
    final masteredTotal = _progress.masteredIds.length;
    final quizzesDone = _progress.quizHistory.length;
    return switch (difficulty) {
      WordDifficulty.beginner => true,
      WordDifficulty.intermediate =>
        masteredTotal >= intermediateRequiredMastered ||
            quizzesDone >= intermediateRequiredQuizzes,
      WordDifficulty.advanced =>
        masteredTotal >= advancedRequiredMastered ||
            quizzesDone >= advancedRequiredQuizzes,
    };
  }

  double levelUnlockProgress(WordDifficulty difficulty) {
    if (isLevelUnlocked(difficulty)) return 1.0;
    final masteredTotal = _progress.masteredIds.length;
    final quizzesDone = _progress.quizHistory.length;
    return switch (difficulty) {
      WordDifficulty.beginner => 1.0,
      WordDifficulty.intermediate => max(
          masteredTotal / intermediateRequiredMastered,
          quizzesDone / intermediateRequiredQuizzes,
        ).clamp(0.0, 1.0),
      WordDifficulty.advanced => max(
          masteredTotal / advancedRequiredMastered,
          quizzesDone / advancedRequiredQuizzes,
        ).clamp(0.0, 1.0),
    };
  }

  String levelUnlockRequirement(WordDifficulty difficulty) {
    return switch (difficulty) {
      WordDifficulty.beginner => 'Unlocked for everyone',
      WordDifficulty.intermediate =>
        'Master $intermediateRequiredMastered pairs or finish $intermediateRequiredQuizzes quiz',
      WordDifficulty.advanced =>
        'Master $advancedRequiredMastered pairs or finish $advancedRequiredQuizzes quizzes',
    };
  }

  void openDifficultyInExplore(WordDifficulty difficulty) {
    _selectedDifficulty = difficulty;
    _selectedCategory = null;
    _searchQuery = '';
    _selectedTabIndex = 1;
    notifyListeners();
  }

  int get dailyGoal => AppConstants.defaultDailyGoal;

  int get todayStudiedCount {
    if (_progress.lastStudyDateIso == _todayIso()) {
      return _progress.dailyStudiedCount;
    }
    return 0;
  }

  double get dailyGoalProgress =>
      (todayStudiedCount / dailyGoal).clamp(0.0, 1.0);

  double get overallMasteryRatio =>
      allPairs.isEmpty ? 0 : _progress.masteredIds.length / allPairs.length;

  int get averageQuizPercentage {
    final history = _progress.quizHistory;
    if (history.isEmpty) return 0;
    final sum = history.fold<int>(0, (acc, item) => acc + item.percentage);
    return (sum / history.length).round();
  }

  bool isSaved(String pairId) => _progress.savedIds.contains(pairId);
  bool isMastered(String pairId) => _progress.masteredIds.contains(pairId);

  Future<void> init() async {
    if (_isInitialized) return;
    final loadedProgress = await _progressRepository.loadProgress();
    final loadedTheme = await _progressRepository.loadThemeMode();
    final onboardingDone = await _progressRepository.loadOnboardingCompleted();
    final loadedReminder = await _progressRepository.loadReminderSettings();
    _progress = loadedProgress;
    _themeMode = loadedTheme;
    _hasCompletedOnboarding = onboardingDone;
    _reminderSettings = loadedReminder;
    await OfflineHiveStore.instance.init();
    await OfflineHiveStore.instance.cacheWordCatalog(allPairs);
    await OfflineHiveStore.instance.mirrorProgress(
      loadedProgress,
      queueSync: false,
    );
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> setReminderEnabled(bool enabled) async {
    _reminderSettings = _reminderSettings.copyWith(enabled: enabled);
    notifyListeners();
    await _progressRepository.saveReminderSettings(_reminderSettings);
  }

  Future<void> setReminderTime(int hour, int minute) async {
    _reminderSettings = _reminderSettings.copyWith(
      hour: hour.clamp(0, 23),
      minute: minute.clamp(0, 59),
      enabled: true,
    );
    notifyListeners();
    await _progressRepository.saveReminderSettings(_reminderSettings);
  }

  Future<void> completeOnboarding() async {
    _hasCompletedOnboarding = true;
    notifyListeners();
    await _progressRepository.saveOnboardingCompleted(true);
  }

  void setTabIndex(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void openCategoryInExplore(String category) {
    _selectedCategory = category;
    _selectedDifficulty = null;
    _searchQuery = '';
    _selectedTabIndex = 1;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setSelectedDifficulty(WordDifficulty? difficulty) {
    if (_selectedDifficulty == difficulty) return;
    _selectedDifficulty = difficulty;
    notifyListeners();
  }

  List<String> get recentSearches => _progress.recentSearches;

  static const List<String> popularSearchTerms = [
    'Calm',
    'Ancient',
    'Borrow',
    'Abundant',
    'Brave',
    'Flexible',
    'Transparent',
    'Logical',
  ];

  List<String> getSearchSuggestions(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return popularSearchTerms;
    }
    final exactPrefix = <String>[];
    final containsMatch = <String>[];
    final seen = <String>{};

    void addCandidate(String term) {
      final lower = term.toLowerCase();
      if (!seen.add(lower)) return;
      if (lower.startsWith(query)) {
        exactPrefix.add(term);
      } else if (lower.contains(query)) {
        containsMatch.add(term);
      }
    }

    for (final pair in allPairs) {
      addCandidate(pair.word);
      addCandidate(pair.opposite);
    }
    return [...exactPrefix, ...containsMatch].take(8).toList();
  }

  Future<void> addRecentSearch(String rawQuery) async {
    final cleaned = rawQuery.trim();
    if (cleaned.length < 2) return;
    final next = List<String>.from(_progress.recentSearches)
      ..removeWhere((item) => item.toLowerCase() == cleaned.toLowerCase())
      ..insert(0, cleaned);
    if (next.length > 8) {
      next.removeRange(8, next.length);
    }
    _progress = _progress.copyWith(recentSearches: next);
    notifyListeners();
    await _progressRepository.saveProgress(_progress);
  }

  Future<void> removeRecentSearch(String query) async {
    final next = List<String>.from(_progress.recentSearches)
      ..removeWhere((item) => item.toLowerCase() == query.toLowerCase());
    _progress = _progress.copyWith(recentSearches: next);
    notifyListeners();
    await _progressRepository.saveProgress(_progress);
  }

  Future<void> clearRecentSearches() async {
    _progress = _progress.copyWith(recentSearches: const <String>[]);
    notifyListeners();
    await _progressRepository.saveProgress(_progress);
  }

  void clearExploreFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _selectedDifficulty = null;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _progressRepository.saveThemeMode(mode);
  }

  Future<void> toggleSaved(String pairId) async {
    final nextSaved = Set<String>.from(_progress.savedIds);
    if (!nextSaved.add(pairId)) {
      nextSaved.remove(pairId);
    }
    _progress = _progress.copyWith(savedIds: nextSaved);
    notifyListeners();
    await _progressRepository.saveProgress(_progress);
    await OfflineHiveStore.instance.mirrorProgress(_progress);
  }

  Future<void> setMastered(String pairId, bool mastered) async {
    final nextMastered = Set<String>.from(_progress.masteredIds);
    if (mastered) {
      nextMastered.add(pairId);
    } else {
      nextMastered.remove(pairId);
    }
    _progress = _touchStudyActivity(
      _progress.copyWith(masteredIds: nextMastered),
      pairId: pairId,
      incrementDaily: mastered,
    );
    notifyListeners();
    await _progressRepository.saveProgress(_progress);
  }

  Future<void> toggleMastered(String pairId) async {
    await setMastered(pairId, !isMastered(pairId));
  }

  Future<void> markStudied(String pairId) async {
    final alreadyCountedToday =
        _progress.studiedIds.contains(pairId) &&
            _progress.lastStudyDateIso == _todayIso();
    _progress = _touchStudyActivity(
      _progress,
      pairId: pairId,
      incrementDaily: !alreadyCountedToday,
    );
    notifyListeners();
    await _progressRepository.saveProgress(_progress);
  }

  Future<void> recordQuizResult(QuizResult result) async {
    final updatedHistory = [result, ..._progress.quizHistory];
    if (updatedHistory.length > 30) {
      updatedHistory.removeRange(30, updatedHistory.length);
    }
    _progress = _touchStudyActivity(
      _progress.copyWith(quizHistory: updatedHistory),
      incrementDaily: true,
    );
    notifyListeners();
    await _progressRepository.saveProgress(_progress);
    await OfflineHiveStore.instance.mirrorProgress(_progress);
  }

  Future<void> resetProgress() async {
    _progress = const LearningProgress();
    notifyListeners();
    await _progressRepository.clearAll();
  }

  List<OppositePair> buildFlashcardDeck({
    String? category,
    bool savedOnly = false,
    bool needsPracticeOnly = false,
    bool shuffle = false,
  }) {
    var deck = allPairs.where((pair) {
      if (category != null && pair.category != category) return false;
      if (savedOnly && !_progress.savedIds.contains(pair.id)) return false;
      if (needsPracticeOnly && _progress.masteredIds.contains(pair.id)) {
        return false;
      }
      return true;
    }).toList();

    if (shuffle && deck.length > 1) {
      deck = List<OppositePair>.from(deck)..shuffle(_random);
    }
    return deck;
  }

  List<QuizQuestion> generateQuiz({
    required QuizMode mode,
    String? category,
    WordDifficulty? difficulty,
    int questionCount = AppConstants.defaultQuizLength,
  }) {
    var pool = _wordRepository.searchPairs(
      category: category,
      difficulty: difficulty,
    );
    if (pool.length < 4) {
      pool = List<OppositePair>.from(allPairs);
    } else {
      pool = List<OppositePair>.from(pool);
    }
    pool.shuffle(_random);

    final selected = pool.take(min(questionCount, pool.length)).toList();
    final distractorSource = allPairs;

    return selected.map((pair) {
      if (mode == QuizMode.contextFill) {
        final correct = pair.contextAnswer;
        final distractors = <String>[pair.contextDistractor];
        final otherWords = distractorSource
            .where((p) => p.id != pair.id)
            .expand((p) => [p.word, p.opposite])
            .where(
              (w) =>
                  w.toLowerCase() != correct.toLowerCase() &&
                  !distractors.any((d) => d.toLowerCase() == w.toLowerCase()),
            )
            .toSet()
            .toList()
          ..shuffle(_random);

        distractors.addAll(otherWords.take(2));
        final options = [correct, ...distractors]..shuffle(_random);

        return QuizQuestion(
          pair: pair,
          mode: mode,
          prompt: pair.contextSentence,
          options: options,
          correctAnswer: correct,
          explanation:
              '"${pair.word}" (${pair.wordDefinition.toLowerCase().replaceAll('.', '')}) is the opposite of "${pair.opposite}". ${pair.usageTip}',
        );
      }

      final askForOpposite = _random.nextBool();
      final cueWord = askForOpposite ? pair.word : pair.opposite;
      final correct = askForOpposite ? pair.opposite : pair.word;

      final sameCategoryPool = distractorSource
          .where((p) => p.id != pair.id && p.category == pair.category)
          .expand((p) => [p.word, p.opposite])
          .where((w) => w.toLowerCase() != correct.toLowerCase())
          .toSet()
          .toList()
        ..shuffle(_random);

      final otherPool = distractorSource
          .where((p) => p.id != pair.id && p.category != pair.category)
          .expand((p) => [p.word, p.opposite])
          .where(
            (w) =>
                w.toLowerCase() != correct.toLowerCase() &&
                !sameCategoryPool.any((s) => s.toLowerCase() == w.toLowerCase()),
          )
          .toSet()
          .toList()
        ..shuffle(_random);

      final distractors = <String>[
        ...sameCategoryPool.take(2),
        ...otherPool,
      ].take(3).toList();

      final options = [correct, ...distractors]..shuffle(_random);

      return QuizQuestion(
        pair: pair,
        mode: mode,
        prompt: cueWord,
        options: options,
        correctAnswer: correct,
        askForOpposite: askForOpposite,
        explanation:
            '"${pair.word}" ↔ "${pair.opposite}". Example: ${askForOpposite ? pair.oppositeExample : pair.wordExample}',
      );
    }).toList();
  }

  LearningProgress _touchStudyActivity(
    LearningProgress base, {
    String? pairId,
    bool incrementDaily = false,
  }) {
    final today = _todayIso();
    final previousDate = base.lastStudyDateIso;
    var streak = base.streakDays;
    var dailyCount = base.dailyStudiedCount;

    if (previousDate != today) {
      if (previousDate != null && _isYesterday(previousDate)) {
        streak = max(1, streak + 1);
      } else {
        streak = 1;
      }
      dailyCount = incrementDaily ? 1 : 0;
    } else if (incrementDaily) {
      dailyCount += 1;
      if (streak == 0) streak = 1;
    }

    final nextStudied = Set<String>.from(base.studiedIds);
    final nextRecent = List<String>.from(base.recentIds);
    if (pairId != null) {
      nextStudied.add(pairId);
      nextRecent.remove(pairId);
      nextRecent.insert(0, pairId);
      if (nextRecent.length > 10) {
        nextRecent.removeRange(10, nextRecent.length);
      }
    }

    return base.copyWith(
      studiedIds: nextStudied,
      recentIds: nextRecent,
      streakDays: streak,
      lastStudyDateIso: today,
      dailyStudiedCount: dailyCount,
    );
  }

  static String _todayIso() {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  static bool _isYesterday(String isoDate) {
    final parts = isoDate.split('-');
    if (parts.length != 3) return false;
    final parsed = DateTime.tryParse(isoDate);
    if (parsed == null) return false;
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final targetStart = DateTime(parsed.year, parsed.month, parsed.day);
    return todayStart.difference(targetStart).inDays == 1;
  }
}
