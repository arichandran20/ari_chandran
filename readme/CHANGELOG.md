# OPPORA Changelog

## 1.0.0 — Release Ready

### Added
- Clean-architecture Flutter app with Material 3 Light & Dark themes and responsive layouts.
- Animated purple-and-white Splash Screen, 3-slide Onboarding, and Login / Sign Up screens.
- Home Dashboard with greeting, search bar, daily word spotlight, learning progress ring, streak tracker, daily challenge shortcuts, 9 category cards, progressive learning levels, and recently studied words.
- **84 opposite-word pairs** across 9 categories (*Daily Life, Emotions, Size, Action, Education, Nature, Personality, Time, Colours*).
- Smart Search with live suggestions, recent searches, and inline definitions/examples.
- Interactive 3D Flashcards with **Previous**, **Flip**, **Next**, **Shuffle**, mastery tracking, and slow/normal TTS.
- Practice & Games: MCQ Quiz with animated donut chart results, Drag-and-Drop Matching Game, Fill-in-the-Blank, Word Scramble, True or False, and 60-Second Vocabulary Challenge.
- Daily Word screen with challenge and 21-day interactive archive calendar.
- Dual-colour highlighted examples (3+ easy sentences per pair) and plain-English usage guides.
- Text-to-Speech pronunciation controls (`flutter_tts`) with slow-speed beginner mode.
- Saved Words with search, category filter, undo remove, revision mode, and Learning History timeline.
- Profile screen, Daily/Weekly Leaderboard podium, milestone badges, and Daily Vocabulary Reminder settings.
- Offline-first caching & sync queue backed by **Hive**.
- Admin Dashboard with Stats, Words, Categories, and Quizzes CRUD.
- Release APK built and saved to `apk/oppora-1.0.0.apk`.

### Verification
- `flutter analyze` — No issues found.
- `flutter test` — 12/12 tests passed across Android Small, iPhone SE, iPhone 14, and Tablet viewports.
