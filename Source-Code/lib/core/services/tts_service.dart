import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  TtsService._();

  static final TtsService instance = TtsService._();

  FlutterTts? _tts;
  bool _initialized = false;

  Future<void> _ensureInit() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final engine = FlutterTts();
      await engine.setLanguage('en-US');
      await engine.setSpeechRate(0.48);
      await engine.setPitch(1.0);
      await engine.setVolume(1.0);
      _tts = engine;
    } catch (_) {
      _tts = null;
    }
  }

  Future<bool> speak(String text) async {
    final cleaned = text.trim();
    if (cleaned.isEmpty) return false;
    await _ensureInit();
    final engine = _tts;
    if (engine == null) return false;
    try {
      await engine.stop();
      await engine.speak(cleaned);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() async {
    final engine = _tts;
    if (engine == null) return;
    try {
      await engine.stop();
    } catch (_) {
      // Ignore stop failures on unsupported platforms or tests.
    }
  }
}
