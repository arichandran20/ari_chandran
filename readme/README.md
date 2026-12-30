# OPPORA

> **Master English opposites with clarity.**

OPPORA is a production-quality Flutter educational application designed to help learners discover, understand, practise, and master English opposite words through curated examples, smart search, interactive flashcards, quizzes, mini-games, and offline-first progress tracking.

## Problem Description & Solution

Learners often find it difficult to practise or apply opposite words without clear examples and regular guidance. **OPPORA** provides focused learning material, dual-colour highlighted sentences, simple English explanations, pronunciation support, and structured practice activities to build lasting confidence.

## Application Outcome

- Search and study opposite words instantly with definitions, phonetics, and real-life examples.
- Practise through interactive flashcards, MCQ quizzes, fill-in-the-blanks, matching games, word scramble, true/false, and 60-second challenges.
- Save favourites, track daily streaks and mastery levels, and revisit learning history anytime — online or offline.

## Key Features

- **Animated Splash Screen**: Purple-and-white gradient background, pulsing OPPORA emblem, floating opposite-word pills, and smooth shimmer loader.
- **3-Slide Onboarding**: *Discover Opposite Words*, *Learn with Real-Life Examples*, and *Improve Vocabulary Through Quizzes* with animated page indicators.
- **Modern Login & Sign Up**: Email/password validation, password strength meter, visibility toggle, Forgot Password sheet, and Google Sign-In UI.
- **Home Dashboard**: Time-aware greeting, search bar, daily word spotlight, learning progress ring, streak tracker, daily challenge shortcuts, categories, and recently studied pairs.
- **Smart Search**: Instant results showing opposites, definitions, and examples with live suggestions and persisted recent searches.
- **Interactive 3D Flashcards**: Front/back flip animation with **Previous**, **Flip**, **Next**, **Shuffle**, **Got It**, and **Still Learning** controls.
- **Practice & Games Suite**:
  - **MCQ Quiz** (Match Opposite & Context Clues) with animated **donut progress chart** result screen.
  - **Drag-and-Drop Matching Game** with combo scoring, sound effects, haptics, and 60s timer.
  - **Fill-in-the-Blank** sentence exercise with progressive hints and validation.
  - **Word Scramble** game with difficulty levels, timers, hints, XP, and coins.
  - **True or False** rapid quiz with explanations after every answer.
  - **60-Second Vocabulary Challenge** with countdown ring and full performance report.
- **Daily Word & Calendar**: New opposite pair every day with TTS, daily challenge, and interactive 21-day archive calendar.
- **Saved Words & Learning History**: Bookmark favourites with search, category filter, undo removal, revision mode, and full study/quiz timeline.
- **Profile, Leaderboard & Badges**: Editable username/avatar, daily & weekly rankings podium, and milestone badges.
- **Light & Dark Modes**: Unified Material 3 theming with persistent theme switcher.

## Categories & Learning Levels

OPPORA ships with **84 curated opposite-word pairs** organized across **9 categories**:

| Category | Pairs |
| --- | ---: |
| Daily Life | 10 |
| Emotions | 10 |
| Size | 10 |
| Action | 10 |
| Education | 20 |
| Nature | 6 |
| Personality | 6 |
| Time | 6 |
| Colours | 6 |

### Progressive Difficulty Unlocking

- **Beginner**: Unlocked for everyone.
- **Intermediate**: Unlocks after mastering **5 pairs** or completing **1 quiz**.
- **Advanced**: Unlocks after mastering **10 pairs** or completing **2 quizzes**.

Every pair includes phonetics, word type, definitions, **3 easy example sentences** with dual-colour highlighting, and a plain-English usage guide.

## Clean Architecture

```text
Source-Code/lib/
├── core/
│   ├── constants/        # App metadata, storage keys, spacing & breakpoints
│   ├── services/         # Text-to-Speech (TtsService)
│   ├── theme/            # Material 3 Light & Dark themes
│   └── utils/            # Responsive layout helpers
├── domain/
│   ├── entities/         # OppositePair, LearningProgress, QuizQuestion, ReminderSettings
│   └── repositories/     # WordRepository & ProgressRepository interfaces
├── data/
│   ├── datasources/      # Curated seed catalog, SharedPreferences, OfflineHiveStore
│   └── repositories/     # Concrete repository implementations
└── presentation/
    ├── controllers/      # OpporaController (ChangeNotifier)
    ├── screens/          # Splash, Onboarding, Auth, Home, Search, Cards, Quiz, Games, Profile, Admin
    └── widgets/          # Reusable cards, flashcards, motion widgets, TTS bar, highlights
```

## Offline Access & Synchronization

OPPORA is built offline-first using **Hive** (`OfflineHiveStore`) alongside `shared_preferences`:

- Caches **downloaded opposite-word pairs**, **bookmarks**, **learning history**, and **completed quizzes** locally in Hive boxes.
- Queues offline progress updates and synchronizes automatically when connectivity is restored.
- Includes an **Offline Access & Sync** screen (**Library → Settings → Offline access & sync**) to view cached counts, simulate offline mode, and trigger manual sync.

## Text-to-Speech & Daily Reminders

### Pronunciation Controls (`flutter_tts`)
- Speaker buttons on Word Detail cards, all 3 example sentences, Daily Word, and both sides of every Flashcard.
- Dedicated **PronunciationControlBar** with **Slow (`0.30` rate)** for beginners and **Normal (`0.48` rate)** speaking speeds, plus **Listen Pair** and **Stop** actions.

### Daily Vocabulary Reminders
- Enable or disable daily vocabulary reminders from **Library → Settings**.
- Choose a preferred reminder time using Material 3 `showTimePicker`.
- Preferences are persisted locally across app restarts.

## Admin Dashboard

Accessible via **Library → Settings → Admin dashboard**, administrators can manage content across 4 tabs:

- **Stats**: Live total word pairs, words studied, mastered count, quizzes taken, average score, bookmarks, active streak, difficulty breakdown, and category counts.
- **Words**: Add, edit, and delete opposite-word pairs (meanings, examples, word type, category, difficulty, usage tips).
- **Categories**: Add, rename (cascading to existing pairs), and delete categories.
- **Quizzes**: Add, edit, and delete custom MCQ quiz questions with explanations.

## Getting Started & Release Build

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run
```

### Build Release APK

```powershell
cd Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\oppora-1.0.0.apk
```

A pre-built release APK is available at [`apk/oppora-1.0.0.apk`](../apk/oppora-1.0.0.apk).

### Responsive Verification

Verified with zero analyzer issues and **12/12 passing tests** across:
- Android Small (`360×640`)
- iPhone SE (`375×667`)
- iPhone 14 (`390×844`)
- Tablet (`768×1024`)
