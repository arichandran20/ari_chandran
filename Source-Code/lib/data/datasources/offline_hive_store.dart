import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../../domain/entities/learning_progress.dart';
import '../../domain/entities/opposite_pair.dart';

class SyncSnapshot {
  const SyncSnapshot({
    this.downloadedWordsCount = 0,
    this.bookmarksCount = 0,
    this.historyCount = 0,
    this.quizzesCount = 0,
    this.pendingChangesCount = 0,
    this.isSyncing = false,
    this.isOnline = true,
    this.lastSyncedAt,
  });

  final int downloadedWordsCount;
  final int bookmarksCount;
  final int historyCount;
  final int quizzesCount;
  final int pendingChangesCount;
  final bool isSyncing;
  final bool isOnline;
  final DateTime? lastSyncedAt;

  SyncSnapshot copyWith({
    int? downloadedWordsCount,
    int? bookmarksCount,
    int? historyCount,
    int? quizzesCount,
    int? pendingChangesCount,
    bool? isSyncing,
    bool? isOnline,
    DateTime? lastSyncedAt,
  }) {
    return SyncSnapshot(
      downloadedWordsCount: downloadedWordsCount ?? this.downloadedWordsCount,
      bookmarksCount: bookmarksCount ?? this.bookmarksCount,
      historyCount: historyCount ?? this.historyCount,
      quizzesCount: quizzesCount ?? this.quizzesCount,
      pendingChangesCount: pendingChangesCount ?? this.pendingChangesCount,
      isSyncing: isSyncing ?? this.isSyncing,
      isOnline: isOnline ?? this.isOnline,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }
}

/// Offline-first cache and sync queue backed by Hive boxes.
///
/// Stores downloaded opposite-word pairs, bookmarks, learning history,
/// completed quizzes, and pending sync operations locally so OPPORA remains
/// 100% usable without an internet connection.
class OfflineHiveStore {
  OfflineHiveStore._();

  static final OfflineHiveStore instance = OfflineHiveStore._();

  static const String wordsBoxName = 'oppora_words_box';
  static const String bookmarksBoxName = 'oppora_bookmarks_box';
  static const String historyBoxName = 'oppora_history_box';
  static const String quizzesBoxName = 'oppora_quizzes_box';
  static const String syncMetaBoxName = 'oppora_sync_meta_box';

  Box<String>? _wordsBox;
  Box<String>? _bookmarksBox;
  Box<String>? _historyBox;
  Box<String>? _quizzesBox;
  Box<String>? _syncMetaBox;

  bool _initialized = false;
  int _pendingChanges = 0;
  DateTime? _lastSyncedAt;

  int get pendingChanges => _pendingChanges;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  bool get isReady => _initialized && _wordsBox != null;

  Future<void> init({String? path}) async {
    if (_initialized) return;
    _initialized = true;
    try {
      if (!kIsWeb) {
        if (path == null || path.isEmpty) {
          // No filesystem path provided (e.g. headless unit test).
          return;
        }
        Hive.init(path);
      }
      _wordsBox = await Hive.openBox<String>(wordsBoxName);
      _bookmarksBox = await Hive.openBox<String>(bookmarksBoxName);
      _historyBox = await Hive.openBox<String>(historyBoxName);
      _quizzesBox = await Hive.openBox<String>(quizzesBoxName);
      _syncMetaBox = await Hive.openBox<String>(syncMetaBoxName);

      final rawPending = _syncMetaBox?.get('pending_changes');
      _pendingChanges = int.tryParse(rawPending ?? '') ?? 0;

      final rawLastSync = _syncMetaBox?.get('last_synced_at');
      _lastSyncedAt =
          rawLastSync == null ? null : DateTime.tryParse(rawLastSync);
    } catch (_) {
      // Gracefully operate in memory-only mode on environments where Hive
      // cannot open a filesystem directory (e.g. headless widget tests).
    }
  }

  /// Caches the complete opposite-word catalog in Hive for offline study.
  Future<void> cacheWordCatalog(List<OppositePair> pairs) async {
    final box = _wordsBox;
    if (box == null) return;
    try {
      final entries = <String, String>{};
      for (final pair in pairs) {
        entries[pair.id] = jsonEncode({
          'id': pair.id,
          'word': pair.word,
          'wordPhonetic': pair.wordPhonetic,
          'wordDefinition': pair.wordDefinition,
          'wordExample': pair.wordExample,
          'opposite': pair.opposite,
          'oppositePhonetic': pair.oppositePhonetic,
          'oppositeDefinition': pair.oppositeDefinition,
          'oppositeExample': pair.oppositeExample,
          'partOfSpeech': pair.partOfSpeech,
          'category': pair.category,
          'difficulty': pair.difficulty.name,
          'usageTip': pair.usageTip,
          'contextSentence': pair.contextSentence,
          'contextAnswer': pair.contextAnswer,
        });
      }
      await box.putAll(entries);
    } catch (_) {
      // Ignore write failures cleanly.
    }
  }

  /// Mirrors bookmarks, learning history, and quiz results into Hive boxes
  /// and increments the pending sync counter until synchronized.
  Future<void> mirrorProgress(
    LearningProgress progress, {
    bool queueSync = true,
  }) async {
    try {
      await _bookmarksBox?.put(
        'saved_ids',
        jsonEncode(progress.savedIds.toList()),
      );
      await _historyBox?.put(
        'studied_ids',
        jsonEncode(progress.studiedIds.toList()),
      );
      await _historyBox?.put(
        'recent_ids',
        jsonEncode(progress.recentIds),
      );
      await _historyBox?.put(
        'mastered_ids',
        jsonEncode(progress.masteredIds.toList()),
      );
      await _quizzesBox?.put(
        'quiz_history',
        jsonEncode(progress.quizHistory.map((q) => q.toJson()).toList()),
      );

      if (queueSync) {
        _pendingChanges += 1;
        await _syncMetaBox?.put('pending_changes', '$_pendingChanges');
      }
    } catch (_) {
      // Ignore write failures cleanly.
    }
  }

  /// Simulates/executes syncing queued offline changes when online.
  Future<SyncSnapshot> syncNow({
    required List<OppositePair> allPairs,
    required LearningProgress progress,
    required bool isOnline,
  }) async {
    if (!isOnline) {
      return snapshot(allPairs: allPairs, progress: progress, isOnline: false);
    }

    await cacheWordCatalog(allPairs);
    await mirrorProgress(progress, queueSync: false);
    await Future<void>.delayed(const Duration(milliseconds: 550));

    _pendingChanges = 0;
    _lastSyncedAt = DateTime.now();
    try {
      await _syncMetaBox?.put('pending_changes', '0');
      await _syncMetaBox?.put(
        'last_synced_at',
        _lastSyncedAt!.toIso8601String(),
      );
    } catch (_) {
      // Ignore write failures cleanly.
    }

    return snapshot(allPairs: allPairs, progress: progress, isOnline: true);
  }

  SyncSnapshot snapshot({
    required List<OppositePair> allPairs,
    required LearningProgress progress,
    bool isOnline = true,
    bool isSyncing = false,
  }) {
    return SyncSnapshot(
      downloadedWordsCount: allPairs.length,
      bookmarksCount: progress.savedIds.length,
      historyCount: progress.studiedIds.length,
      quizzesCount: progress.quizHistory.length,
      pendingChangesCount: _pendingChanges,
      isOnline: isOnline,
      isSyncing: isSyncing,
      lastSyncedAt: _lastSyncedAt,
    );
  }
}
