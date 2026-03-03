import 'package:flutter/material.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

class RealTimeTranslationWidget extends StatefulWidget {
  final String sourceText;
  final String sourceLanguage;

  const RealTimeTranslationWidget({
    super.key,
    required this.sourceText,
    required this.sourceLanguage,
  });

  @override
  State<RealTimeTranslationWidget> createState() =>
      _RealTimeTranslationWidgetState();
}

class _RealTimeTranslationWidgetState extends State<RealTimeTranslationWidget> {
  String _translatedText = '';
  bool _isTranslating = false;
  String _targetLanguage = 'vi'; // Default to Vietnamese
  OnDeviceTranslator? _translator;

  final Map<String, String> _languageNames = {
    'en': 'English',
    'vi': 'Vietnamese',
    'zh': 'Chinese',
    'ja': 'Japanese',
    'ko': 'Korean',
    'es': 'Spanish',
    'fr': 'French',
    'de': 'German',
    'it': 'Italian',
    'pt': 'Portuguese',
    'th': 'Thai',
    'id': 'Indonesian',
  };

  @override
  void initState() {
    super.initState();
    // Set target language to avoid duplicate with source
    if (_targetLanguage == widget.sourceLanguage) {
      // If default target is same as source, switch to English
      _targetLanguage = widget.sourceLanguage == 'en' ? 'vi' : 'en';
    }
    // Auto-translate on init
    _translateText();
  }

  Future<void> _translateText() async {
    if (widget.sourceText.isEmpty) return;

    setState(() {
      _isTranslating = true;
    });

    try {
      // Close previous translator if exists
      await _translator?.close();

      // Create new translator
      _translator = OnDeviceTranslator(
        sourceLanguage: TranslateLanguage.values.firstWhere(
          (lang) => lang.bcpCode == widget.sourceLanguage,
          orElse: () => TranslateLanguage.english,
        ),
        targetLanguage: TranslateLanguage.values.firstWhere(
          (lang) => lang.bcpCode == _targetLanguage,
          orElse: () => TranslateLanguage.vietnamese,
        ),
      );

      final translated = await _translator!.translateText(widget.sourceText);

      if (mounted) {
        setState(() {
          _translatedText = translated;
          _isTranslating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _translatedText = 'Translation error: ${e.toString()}';
          _isTranslating = false;
        });
      }
    }
  }

  void _changeTargetLanguage(String newLanguage) {
    setState(() {
      _targetLanguage = newLanguage;
    });
    _translateText();
  }

  @override
  void dispose() {
    _translator?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.translate, color: Colors.blue),
                    const SizedBox(width: 8),
                    const Text(
                      'Real-Time Translation',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                // Language selector
                DropdownButton<String>(
                  value: _targetLanguage,
                  items: _languageNames.entries
                      .where((entry) => entry.key != widget.sourceLanguage)
                      .map((entry) => DropdownMenuItem(
                            value: entry.key,
                            child: Text(entry.value),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      _changeTargetLanguage(value);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Translation direction
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _languageNames[widget.sourceLanguage] ?? 'Unknown',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, size: 16),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _languageNames[_targetLanguage] ?? 'Unknown',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            // Translated text
            if (_isTranslating)
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 8),
                    Text('Translating...'),
                  ],
                ),
              )
            else
              SelectableText(
                _translatedText.isEmpty
                    ? 'Translation will appear here'
                    : _translatedText,
                style: TextStyle(
                  fontSize: 16,
                  color: _translatedText.isEmpty ? Colors.grey : Colors.black,
                  fontStyle: _translatedText.isEmpty
                      ? FontStyle.italic
                      : FontStyle.normal,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
