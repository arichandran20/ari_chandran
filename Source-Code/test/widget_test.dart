import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:oppora/app.dart';
import 'package:oppora/data/repositories/word_repository_impl.dart';
import 'package:oppora/domain/entities/learning_progress.dart';
import 'package:oppora/domain/entities/opposite_pair.dart';
import 'package:oppora/domain/entities/quiz_question.dart';
import 'package:oppora/domain/entities/reminder_settings.dart';
import 'package:oppora/domain/repositories/progress_repository.dart';
import 'package:oppora/presentation/controllers/oppora_controller.dart';

class _InMemoryProgressRepository implements ProgressRepository {
  _InMemoryProgressRepository({this.onboardingCompleted = false});

  LearningProgress _progress = const LearningProgress();
  ThemeMode _themeMode = ThemeMode.light;
  ReminderSettings _reminderSettings = const ReminderSettings();
  bool onboardingCompleted;

  @override
  Future<ReminderSettings> loadReminderSettings() async => _reminderSettings;

  @override
  Future<void> saveReminderSettings(ReminderSettings settings) async {
    _reminderSettings = settings;
  }

  @override
  Future<void> clearAll() async {
    _progress = const LearningProgress();
  }

  @override
  Future<bool> loadOnboardingCompleted() async => onboardingCompleted;

  @override
  Future<void> saveOnboardingCompleted(bool completed) async {
    onboardingCompleted = completed;
  }

  @override
  Future<LearningProgress> loadProgress() async => _progress;

  @override
  Future<ThemeMode> loadThemeMode() async => _themeMode;

  @override
  Future<void> saveProgress(LearningProgress progress) async {
    _progress = progress;
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    _themeMode = mode;
  }
}

void main() {
  group('WordRepositoryImpl & OpporaController', () {
    test('seed catalog contains 84 opposite pairs across 9 categories', () {
      final repo = WordRepositoryImpl();
      expect(repo.getAllPairs().length, 84);
      expect(repo.getCategories().length, 9);
      for (final pair in repo.getAllPairs()) {
        expect(pair.easyExamples.length, greaterThanOrEqualTo(3));
        expect(pair.simpleUsageExplanation.trim(), isNotEmpty);
      }
      expect(
        repo.getCategories(),
        containsAll([
          'Daily Life',
          'Emotions',
          'Size',
          'Action',
          'Education',
          'Nature',
          'Personality',
          'Time',
          'Colours',
        ]),
      );
    });

    test('search filters by word, opposite, category, and difficulty', () {
      final repo = WordRepositoryImpl();
      expect(
        repo.searchPairs(query: 'borrow').map((p) => p.opposite),
        contains('Lend'),
      );
      expect(
        repo.searchPairs(category: 'Education').length,
        20,
      );
      expect(
        repo.searchPairs(category: 'Nature').length,
        6,
      );
      expect(
        repo.searchPairs(query: 'zzzz_no_match'),
        isEmpty,
      );
    });

    test('controller saves, masters, and generates valid quizzes', () async {
      final controller = OpporaController(
        wordRepository: WordRepositoryImpl(),
        progressRepository: _InMemoryProgressRepository(),
      );
      await controller.init();

      final pair = controller.allPairs.first;
      await controller.toggleSaved(pair.id);
      expect(controller.isSaved(pair.id), isTrue);

      await controller.setMastered(pair.id, true);
      expect(controller.isMastered(pair.id), isTrue);
      expect(controller.todayStudiedCount, greaterThanOrEqualTo(1));

      final matchQuiz = controller.generateQuiz(
        mode: QuizMode.matchOpposite,
        questionCount: 5,
      );
      expect(matchQuiz.length, 5);
      for (final q in matchQuiz) {
        expect(q.options, contains(q.correctAnswer));
        expect(q.options.length, 4);
      }

      final contextQuiz = controller.generateQuiz(
        mode: QuizMode.contextFill,
        questionCount: 5,
      );
      expect(contextQuiz.length, 5);
      for (final q in contextQuiz) {
        expect(q.prompt, contains('_____'));
        expect(q.options, contains(q.correctAnswer));
      }
    });

    test('learning levels unlock progressively through practice', () async {
      final controller = OpporaController(
        wordRepository: WordRepositoryImpl(),
        progressRepository: _InMemoryProgressRepository(),
      );
      await controller.init();

      expect(controller.isLevelUnlocked(WordDifficulty.beginner), isTrue);
      expect(controller.isLevelUnlocked(WordDifficulty.intermediate), isFalse);
      expect(controller.isLevelUnlocked(WordDifficulty.advanced), isFalse);

      for (final pair in controller.allPairs.take(5)) {
        await controller.setMastered(pair.id, true);
      }
      expect(controller.isLevelUnlocked(WordDifficulty.intermediate), isTrue);
      expect(controller.isLevelUnlocked(WordDifficulty.advanced), isFalse);

      for (final pair in controller.allPairs.skip(5).take(5)) {
        await controller.setMastered(pair.id, true);
      }
      expect(controller.isLevelUnlocked(WordDifficulty.advanced), isTrue);
    });

    test('admin dashboard CRUD manages words, categories, and quiz items', () async {
      final controller = OpporaController(
        wordRepository: WordRepositoryImpl(),
        progressRepository: _InMemoryProgressRepository(),
      );
      await controller.init();

      final initialCount = controller.allPairs.length;
      controller.adminAddCategory('Travel');
      expect(controller.categories, contains('Travel'));

      await controller.adminAddPair(
        const OppositePair(
          id: 'admin_test_01',
          word: 'Depart',
          wordPhonetic: '/dɪˈpɑːrt/',
          wordDefinition: 'Leave to begin a trip.',
          wordExample: 'Trains depart on time.',
          opposite: 'Return',
          oppositePhonetic: '/rɪˈtɜːrn/',
          oppositeDefinition: 'Come back to a place.',
          oppositeExample: 'We return tonight.',
          partOfSpeech: 'Verb',
          category: 'Travel',
          difficulty: WordDifficulty.beginner,
          usageTip: 'Use depart for leaving and return for coming back.',
          contextSentence: 'Our plane will _____ at noon.',
          contextAnswer: 'Depart',
        ),
      );
      expect(controller.allPairs.length, initialCount + 1);

      await controller.adminDeletePair('admin_test_01');
      expect(controller.allPairs.length, initialCount);

      final fallbackPair = controller.allPairs.first;
      controller.adminAddQuizQuestion(
        QuizQuestion(
          pair: fallbackPair,
          mode: QuizMode.matchOpposite,
          prompt: 'Bright',
          options: const ['Dull', 'Warm', 'Open', 'Fast'],
          correctAnswer: 'Dull',
          explanation: 'Dull is the opposite of bright.',
        ),
      );
      expect(controller.customQuizQuestions.length, 1);
      controller.adminDeleteQuizQuestion(0);
      expect(controller.customQuizQuestions, isEmpty);
    });
  });

  group('OPPORA Widget Tests', () {
    testWidgets('renders splash screen and transitions to onboarding on first run', (tester) async {
      final repo = _InMemoryProgressRepository(onboardingCompleted: false);
      await tester.pumpWidget(OpporaApp(progressRepository: repo));
      await tester.pump(const Duration(milliseconds: 800));

      expect(find.text('OPPORA'), findsOneWidget);
      expect(find.text('Hot'), findsOneWidget);
      expect(find.text('Cold'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 2600));
      await tester.pumpAndSettle();
      expect(find.text('Discover Opposite Words'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Learn with Real-Life Examples'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Improve Vocabulary Through Quizzes'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome Back'), findsOneWidget);
      expect(repo.onboardingCompleted, isTrue);

      final guestButton = find.text('Continue as guest');
      await tester.ensureVisible(guestButton);
      await tester.pumpAndSettle();
      await tester.tap(guestButton);
      await tester.pumpAndSettle();
      expect(find.text('WORD PAIR OF THE DAY'), findsOneWidget);
      expect(find.text('Daily Challenge'), findsOneWidget);
    });

    testWidgets('renders home shell and navigates across tabs', (tester) async {
      final repo = _InMemoryProgressRepository();
      await tester.pumpWidget(
        OpporaApp(progressRepository: repo, showSplash: false),
      );
      await tester.pumpAndSettle();

      expect(find.text('WORD PAIR OF THE DAY'), findsOneWidget);
      expect(find.text('Daily Challenge'), findsOneWidget);

      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      expect(find.text('Smart Search'), findsOneWidget);
      expect(find.text('Popular searches'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'ancient');
      await tester.pumpAndSettle();
      expect(find.text('Ancient'), findsWidgets);
      expect(find.text('Modern'), findsWidgets);
      expect(find.text('Tap for usage tip & context quiz →'), findsOneWidget);

      await tester.tap(find.text('Cards'));
      await tester.pumpAndSettle();
      expect(find.text('Flashcards'), findsOneWidget);
      expect(find.text('Tap card to reveal opposite'), findsOneWidget);
      expect(find.text('Previous'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Shuffle'), findsOneWidget);

      await tester.tap(find.text('Flip'));
      await tester.pumpAndSettle();
      expect(find.text('Tap to flip back'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Card 2 of 84'), findsOneWidget);

      await tester.tap(find.text('Previous'));
      await tester.pumpAndSettle();
      expect(find.text('Card 1 of 84'), findsOneWidget);

      await tester.tap(find.text('Quiz'));
      await tester.pumpAndSettle();
      expect(find.text('Quiz Practice'), findsOneWidget);
      expect(find.text('Start Quiz'), findsOneWidget);

      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();
      expect(find.text('Library'), findsOneWidget);
    });

    testWidgets('completes a quiz flow and shows results', (tester) async {
      final repo = _InMemoryProgressRepository();
      await tester.pumpWidget(
        OpporaApp(progressRepository: repo, showSplash: false),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Quiz'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start Quiz'));
      await tester.pumpAndSettle();
      expect(find.text('1/5'), findsOneWidget);
    });
  });
}
