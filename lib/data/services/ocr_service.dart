import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_mlkit_language_id/google_mlkit_language_id.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import '../models/ocr_result.dart' as models;
import 'image_processing_service.dart';

class OCRService {
  final textRecognizer = TextRecognizer();
  final imageProcessingService = ImageProcessingService();
  final languageIdentifier = LanguageIdentifier(confidenceThreshold: 0.5);

  /// Scan document from image file with automatic enhancement
  ///
  /// Parameters:
  ///   - imageFile: File to scan
  ///   - enhanceImage: Whether to apply image enhancement (default: true)
  ///
  /// Returns:
  ///   - OCRResult with text and confidence
  ///
  /// Throws:
  ///   - OCRException if recognition fails
  Future<models.OCRResult> scanDocument(
    File imageFile, {
    bool enhanceImage = true,
  }) async {
    try {
      File processedFile = imageFile;

      // Apply image enhancement for better OCR accuracy
      if (enhanceImage) {
        try {
          processedFile = await imageProcessingService.enhanceForOCR(imageFile);
        } catch (e) {
          // If enhancement fails, continue with original image
          debugPrint('Image enhancement failed, using original: $e');
        }
      }

      final inputImage = InputImage.fromFile(processedFile);
      final recognizedText = await textRecognizer.processImage(inputImage);

      // Clean up processed file if it's different from original
      if (processedFile.path != imageFile.path) {
        try {
          await processedFile.delete();
        } catch (e) {
          debugPrint('Failed to delete processed file: $e');
        }
      }

      final detectedLanguage = await _detectLanguage(recognizedText);

      return models.OCRResult(
        text: recognizedText.text,
        confidence: _calculateConfidence(recognizedText),
        blocks: recognizedText.blocks
            .map((b) =>
                models.TextBlock(text: b.text, boundingBox: b.boundingBox))
            .toList(),
        language: detectedLanguage,
        wordCount: _countWords(recognizedText.text),
      );
    } catch (e) {
      throw OCRException('Failed to recognize text: ${e.toString()}');
    }
  }

  /// Scan document without enhancement (faster but less accurate)
  Future<models.OCRResult> scanDocumentFast(File imageFile) async {
    return scanDocument(imageFile, enhanceImage: false);
  }

  /// Calculate confidence score based on text quality
  double _calculateConfidence(RecognizedText text) {
    if (text.text.isEmpty) return 0.0;

    // Calculate confidence based on:
    // 1. Text length
    // 2. Number of blocks
    // 3. Average block size

    final textLength = text.text.length;
    final blockCount = text.blocks.length;

    if (blockCount == 0) return 0.0;

    // Higher confidence for more structured text
    final avgBlockLength = textLength / blockCount;

    // Normalize confidence score
    double confidence = 0.5; // Base confidence

    // Bonus for longer text
    if (textLength > 100) confidence += 0.2;
    if (textLength > 500) confidence += 0.1;

    // Bonus for well-structured text
    if (avgBlockLength > 20) confidence += 0.1;
    if (blockCount > 3) confidence += 0.1;

    return confidence.clamp(0.0, 1.0);
  }

  /// Detect primary language in text using ML Kit
  Future<String> _detectLanguage(RecognizedText text) async {
    if (text.text.isEmpty) return 'en';

    try {
      final languageCode = await languageIdentifier.identifyLanguage(text.text);

      // If undetermined or confidence too low, fallback to regex
      if (languageCode == 'und' || languageCode.isEmpty) {
        return _detectLanguageFallback(text);
      }

      return languageCode;
    } catch (e) {
      debugPrint('Language detection error: $e');
      return _detectLanguageFallback(text);
    }
  }

  /// Fallback language detection using character sets
  String _detectLanguageFallback(RecognizedText text) {
    // Simple language detection based on character sets
    final hasVietnamese = RegExp(
        r'[àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ]',
        caseSensitive: false);
    final hasChinese = RegExp(r'[\u4e00-\u9fa5]');
    final hasJapanese = RegExp(r'[\u3040-\u309f\u30a0-\u30ff]');
    final hasKorean = RegExp(r'[\uac00-\ud7af]');

    if (hasVietnamese.hasMatch(text.text)) return 'vi';
    if (hasChinese.hasMatch(text.text)) return 'zh';
    if (hasJapanese.hasMatch(text.text)) return 'ja';
    if (hasKorean.hasMatch(text.text)) return 'ko';

    return 'en'; // Default to English
  }

  /// Count words in text
  int _countWords(String text) {
    if (text.isEmpty) return 0;
    return text
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .length;
  }

  void dispose() {
    textRecognizer.close();
    languageIdentifier.close();
  }
}

// Exceptions
class OCRException implements Exception {
  final String message;
  OCRException(this.message);

  @override
  String toString() => 'OCRException: $message';
}
