import 'package:material_ui/material_ui.dart';

import '../entities/learning_progress.dart';

abstract interface class ProgressRepository {
  Future<LearningProgress> loadProgress();

  Future<void> saveProgress(LearningProgress progress);

  Future<ThemeMode> loadThemeMode();

  Future<void> saveThemeMode(ThemeMode mode);

  Future<bool> loadOnboardingCompleted();

  Future<void> saveOnboardingCompleted(bool completed);

  Future<void> clearAll();
}
