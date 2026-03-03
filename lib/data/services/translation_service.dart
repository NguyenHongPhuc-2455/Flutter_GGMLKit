import 'package:google_mlkit_translation/google_mlkit_translation.dart';

class TranslationService {
  final Map<String, OnDeviceTranslator> _translators = {};

  /// Translate text from source to target language
  ///
  /// Parameters:
  ///   - text: Text to translate
  ///   - from: Source language code (e.g., 'en')
  ///   - to: Target language code (e.g., 'vi')
  ///
  /// Returns:
  ///   - Translated text
  ///
  /// Throws:
  ///   - TranslationException if translation fails
  Future<String> translate({
    required String text,
    required String from,
    required String to,
  }) async {
    try {
      final key = '${from}_$to';

      // Get or create translator
      if (!_translators.containsKey(key)) {
        final translator = OnDeviceTranslator(
          sourceLanguage: TranslateLanguage.values.firstWhere(
            (l) => l.bcpCode == from,
          ),
          targetLanguage: TranslateLanguage.values.firstWhere(
            (l) => l.bcpCode == to,
          ),
        );
        _translators[key] = translator;
      }

      final translator = _translators[key]!;

      // Check if model is downloaded
      final modelManager = OnDeviceTranslatorModelManager();
      final isDownloaded = await modelManager.isModelDownloaded(to);

      if (!isDownloaded) {
        throw TranslationException(
          'Model for $to not downloaded. Please download it first.',
        );
      }

      // Translate
      final translated = await translator.translateText(text);
      return translated;
    } catch (e) {
      throw TranslationException('Translation failed: ${e.toString()}');
    }
  }

  /// Download translation model
  Future<void> downloadModel(String languageCode) async {
    final modelManager = OnDeviceTranslatorModelManager();
    await modelManager.downloadModel(languageCode);
  }

  /// Check if model is downloaded
  Future<bool> isModelDownloaded(String languageCode) async {
    final modelManager = OnDeviceTranslatorModelManager();
    return await modelManager.isModelDownloaded(languageCode);
  }

  void dispose() {
    for (var translator in _translators.values) {
      translator.close();
    }
    _translators.clear();
  }
}

class TranslationException implements Exception {
  final String message;
  TranslationException(this.message);

  @override
  String toString() => 'TranslationException: $message';
}
