import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/learning_progress.dart';
import '../../domain/entities/reminder_settings.dart';

class LocalProgressDataSource {
  Future<LearningProgress> loadProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(AppConstants.progressStorageKey);
      if (raw == null || raw.isEmpty) {
        return const LearningProgress();
      }
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return LearningProgress.fromJson(decoded);
      }
      if (decoded is Map) {
        return LearningProgress.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      // Fall back to empty progress if storage is unavailable or corrupted.
    }
    return const LearningProgress();
  }

  Future<void> saveProgress(LearningProgress progress) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        AppConstants.progressStorageKey,
        jsonEncode(progress.toJson()),
      );
    } catch (_) {
      // Ignore write failures in environments without persistent storage.
    }
  }

  Future<ThemeMode> loadThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(AppConstants.themeModeStorageKey);
      return ThemeMode.values.firstWhere(
        (mode) => mode.name == raw,
        orElse: () => ThemeMode.system,
      );
    } catch (_) {
      return ThemeMode.system;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.themeModeStorageKey, mode.name);
    } catch (_) {
      // Ignore write failures in environments without persistent storage.
    }
  }

  Future<bool> loadOnboardingCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(AppConstants.onboardingCompletedKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveOnboardingCompleted(bool completed) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.onboardingCompletedKey, completed);
    } catch (_) {
      // Ignore write failures in environments without persistent storage.
    }
  }

  Future<ReminderSettings> loadReminderSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(AppConstants.reminderSettingsKey);
      if (raw == null || raw.isEmpty) {
        return const ReminderSettings();
      }
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return ReminderSettings.fromJson(decoded);
      }
      if (decoded is Map) {
        return ReminderSettings.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      // Fall back to default reminder settings.
    }
    return const ReminderSettings();
  }

  Future<void> saveReminderSettings(ReminderSettings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        AppConstants.reminderSettingsKey,
        jsonEncode(settings.toJson()),
      );
    } catch (_) {
      // Ignore write failures in environments without persistent storage.
    }
  }

  Future<void> clearAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.progressStorageKey);
    } catch (_) {
      // Ignore write failures in environments without persistent storage.
    }
  }
}
