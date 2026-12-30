import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:oppora/app.dart';
import 'package:oppora/domain/entities/learning_progress.dart';
import 'package:oppora/domain/entities/reminder_settings.dart';
import 'package:oppora/domain/repositories/progress_repository.dart';

class _AuditProgressRepository implements ProgressRepository {
  LearningProgress _progress = const LearningProgress();
  ThemeMode _themeMode = ThemeMode.light;
  ReminderSettings _reminderSettings = const ReminderSettings();
  bool _onboardingCompleted = true;

  @override
  Future<void> clearAll() async {
    _progress = const LearningProgress();
  }

  @override
  Future<bool> loadOnboardingCompleted() async => _onboardingCompleted;

  @override
  Future<LearningProgress> loadProgress() async => _progress;

  @override
  Future<ReminderSettings> loadReminderSettings() async => _reminderSettings;

  @override
  Future<ThemeMode> loadThemeMode() async => _themeMode;

  @override
  Future<void> saveOnboardingCompleted(bool completed) async {
    _onboardingCompleted = completed;
  }

  @override
  Future<void> saveProgress(LearningProgress progress) async {
    _progress = progress;
  }

  @override
  Future<void> saveReminderSettings(ReminderSettings settings) async {
    _reminderSettings = settings;
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    _themeMode = mode;
  }
}

void main() {
  const viewports = <String, Size>{
    'Android Small (360x640)': Size(360, 640),
    'iPhone SE (375x667)': Size(375, 667),
    'iPhone 14 (390x844)': Size(390, 844),
    'Tablet (768x1024)': Size(768, 1024),
  };

  for (final entry in viewports.entries) {
    testWidgets('No UI overflow across main tabs on ${entry.key}',
        (tester) async {
      tester.view.physicalSize = entry.value;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final repo = _AuditProgressRepository();
      await tester.pumpWidget(
        OpporaApp(progressRepository: repo, showSplash: false),
      );
      await tester.pumpAndSettle();

      // Home tab
      expect(tester.takeException(), isNull);

      // Navigate through every primary tab
      for (final tabLabel in ['Search', 'Cards', 'Quiz', 'Saved']) {
        await tester.tap(find.text(tabLabel));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Tab: $tabLabel');
      }

      // Return to Home
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
