abstract final class AppConstants {
  static const String appName = 'OPPORA';
  static const String appTagline = 'Master English opposites with clarity';

  // Local storage keys
  static const String progressStorageKey = 'oppora_learning_progress_v1';
  static const String themeModeStorageKey = 'oppora_theme_mode_v1';
  static const String onboardingCompletedKey = 'oppora_onboarding_completed_v1';
  static const String reminderSettingsKey = 'oppora_reminder_settings_v1';

  // Learning defaults
  static const int defaultDailyGoal = 8;
  static const int defaultQuizLength = 5;

  // Responsive breakpoints (logical pixels)
  static const double compactBreakpoint = 600;
  static const double expandedBreakpoint = 960;
  static const double maxContentWidth = 1120;
  static const double maxReadingWidth = 720;
}
