import 'package:flutter_tts/flutter_tts.dart';

enum SpeechSpeed {
  slow(label: 'Slow', rate: 0.30, description: 'Clear pace for beginners'),
  normal(label: 'Normal', rate: 0.48, description: 'Natural speaking pace');

  const SpeechSpeed({
    required this.label,
    required this.rate,
    required this.description,
  });

  final String label;
  final double rate;
  final String description;
}

class TtsService {
  TtsService._();

  static final TtsService instance = TtsService._();

  FlutterTts? _tts;
  bool _initialized = false;
  SpeechSpeed _speed = SpeechSpeed.normal;
  String _language = 'en-US';

  SpeechSpeed get speed => _speed;
  String get language => _language;
  bool get isSlowMode => _speed == SpeechSpeed.slow;

  Future<void> _ensureInit() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final engine = FlutterTts();
      await engine.setLanguage(_language);
      await engine.setSpeechRate(_speed.rate);
      await engine.setPitch(1.0);
      await engine.setVolume(1.0);
      _tts = engine;
    } catch (_) {
      _tts = null;
    }
  }

  Future<void> setSpeed(SpeechSpeed speed) async {
    _speed = speed;
    await _ensureInit();
    try {
      await _tts?.setSpeechRate(speed.rate);
    } catch (_) {
      // Ignore on unsupported platforms or tests.
    }
  }

  Future<void> setLanguage(String language) async {
    _language = language;
    await _ensureInit();
    try {
      await _tts?.setLanguage(language);
    } catch (_) {
      // Ignore on unsupported platforms or tests.
    }
  }

  Future<bool> speak(String text, {SpeechSpeed? speedOverride}) async {
    final cleaned = text.trim();
    if (cleaned.isEmpty) return false;
    await _ensureInit();
    final engine = _tts;
    if (engine == null) return false;
    try {
      await engine.stop();
      if (speedOverride != null) {
        await engine.setSpeechRate(speedOverride.rate);
      } else {
        await engine.setSpeechRate(_speed.rate);
      }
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
