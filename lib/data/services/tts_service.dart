import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;

  /// Initialize TTS
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await _flutterTts.setLanguage("en-US");
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);
      _isInitialized = true;
    } catch (e) {
      throw TTSException('Failed to initialize TTS: ${e.toString()}');
    }
  }

  /// Speak text
  Future<void> speak(String text, {String? language}) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      if (language != null) {
        await _flutterTts.setLanguage(language);
      }
      await _flutterTts.speak(text);
    } catch (e) {
      throw TTSException('Failed to speak: ${e.toString()}');
    }
  }

  /// Stop speaking
  Future<void> stop() async {
    try {
      await _flutterTts.stop();
    } catch (e) {
      // Ignore errors when stopping
    }
  }

  /// Check if speaking
  Future<bool> get isSpeaking async {
    try {
      return await _flutterTts.awaitSpeakCompletion(false);
    } catch (e) {
      return false;
    }
  }

  /// Dispose
  void dispose() {
    _flutterTts.stop();
  }
}

class TTSException implements Exception {
  final String message;
  TTSException(this.message);

  @override
  String toString() => 'TTSException: $message';
}
