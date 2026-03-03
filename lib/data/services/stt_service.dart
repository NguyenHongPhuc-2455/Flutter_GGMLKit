import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';

class STTService {
  final SpeechToText _speech = SpeechToText();
  bool _isInitialized = false;
  bool _isListening = false;

  /// Initialize STT
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      // Request microphone permission explicitly
      var status = await Permission.microphone.status;
      if (!status.isGranted) {
        status = await Permission.microphone.request();
        if (!status.isGranted) {
          throw STTException('Microphone permission denied');
        }
      }

      _isInitialized = await _speech.initialize(
        onError: (error) => debugPrint('STT Error: $error'),
        onStatus: (status) => debugPrint('STT Status: $status'),
        // debugLogging: true, // Uncomment for detailed logs
      );

      if (!_isInitialized) {
        throw STTException('Speech recognition not available on this device.\n'
            'Please verify you have the Google App installed and enabled.');
      }

      return _isInitialized;
    } catch (e) {
      if (e is STTException) rethrow;
      throw STTException('Failed to initialize STT: ${e.toString()}');
    }
  }

  /// Start listening
  Future<void> startListening({
    required Function(String) onResult,
    String? localeId,
  }) async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) {
        throw STTException('STT not available');
      }
    }

    if (_isListening) {
      await stopListening();
    }

    try {
      _isListening = true;
      await _speech.listen(
        onResult: (result) {
          onResult(result.recognizedWords);
        },
        localeId: localeId ?? 'en_US',
        listenOptions: SpeechListenOptions(listenMode: ListenMode.confirmation),
      );
    } catch (e) {
      _isListening = false;
      throw STTException('Failed to start listening: ${e.toString()}');
    }
  }

  /// Stop listening
  Future<void> stopListening() async {
    if (_isListening) {
      try {
        await _speech.stop();
        _isListening = false;
      } catch (e) {
        // Ignore errors when stopping
      }
    }
  }

  /// Cancel listening
  Future<void> cancel() async {
    if (_isListening) {
      try {
        await _speech.cancel();
        _isListening = false;
      } catch (e) {
        // Ignore errors when canceling
      }
    }
  }

  /// Check if listening
  bool get isListening => _isListening;

  /// Check if available
  bool get isAvailable => _isInitialized;

  /// Get available locales
  Future<List<LocaleName>> get locales async {
    if (!_isInitialized) {
      await initialize();
    }
    return await _speech.locales();
  }

  /// Dispose
  void dispose() {
    _speech.stop();
  }
}

class STTException implements Exception {
  final String message;
  STTException(this.message);

  @override
  String toString() => 'STTException: $message';
}
