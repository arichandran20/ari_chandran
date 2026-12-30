import 'package:material_ui/material_ui.dart';

import '../../domain/entities/learning_progress.dart';
import '../../domain/entities/reminder_settings.dart';
import '../../domain/repositories/progress_repository.dart';
import '../datasources/local_progress_datasource.dart';

class ProgressRepositoryImpl implements ProgressRepository {
  ProgressRepositoryImpl({LocalProgressDataSource? dataSource})
      : _dataSource = dataSource ?? LocalProgressDataSource();

  final LocalProgressDataSource _dataSource;

  @override
  Future<LearningProgress> loadProgress() => _dataSource.loadProgress();

  @override
  Future<void> saveProgress(LearningProgress progress) =>
      _dataSource.saveProgress(progress);

  @override
  Future<ThemeMode> loadThemeMode() => _dataSource.loadThemeMode();

  @override
  Future<void> saveThemeMode(ThemeMode mode) =>
      _dataSource.saveThemeMode(mode);

  @override
  Future<bool> loadOnboardingCompleted() =>
      _dataSource.loadOnboardingCompleted();

  @override
  Future<void> saveOnboardingCompleted(bool completed) =>
      _dataSource.saveOnboardingCompleted(completed);

  @override
  Future<ReminderSettings> loadReminderSettings() =>
      _dataSource.loadReminderSettings();

  @override
  Future<void> saveReminderSettings(ReminderSettings settings) =>
      _dataSource.saveReminderSettings(settings);

  @override
  Future<void> clearAll() => _dataSource.clearAll();
}
