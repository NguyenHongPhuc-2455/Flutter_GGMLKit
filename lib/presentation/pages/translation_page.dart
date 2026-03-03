import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/translation/translation_bloc.dart';
import '../bloc/translation/translation_event.dart';
import '../bloc/translation/translation_state.dart';
import '../../data/services/translation_service.dart';
import '../../data/services/tts_service.dart';
import '../../data/services/stt_service.dart';

class TranslationPage extends StatefulWidget {
  final String? initialText;

  const TranslationPage({super.key, this.initialText});

  @override
  State<TranslationPage> createState() => _TranslationPageState();
}

class _TranslationPageState extends State<TranslationPage> {
  final TextEditingController _textController = TextEditingController();
  final TTSService _ttsService = TTSService();
  final STTService _sttService = STTService();

  String _sourceLanguage = 'en';
  String _targetLanguage = 'vi';
  bool _isListening = false;
  bool _isSpeaking = false;
  String _translatedText = '';

  // Extended language list
  final Map<String, String> _languages = {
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
    'ru': 'Russian',
    'ar': 'Arabic',
    'hi': 'Hindi',
    'th': 'Thai',
    'id': 'Indonesian',
  };

  @override
  void initState() {
    super.initState();
    if (widget.initialText != null) {
      _textController.text = widget.initialText!;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _ttsService.dispose();
    _sttService.dispose();
    super.dispose();
  }

  Future<void> _speakTranslation() async {
    if (_translatedText.isEmpty) return;

    setState(() => _isSpeaking = true);
    try {
      await _ttsService.speak(_translatedText, language: _targetLanguage);
    } finally {
      if (mounted) {
        setState(() => _isSpeaking = false);
      }
    }
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _sttService.stopListening();
      setState(() => _isListening = false);
    } else {
      setState(() => _isListening = true);
      try {
        await _sttService.startListening(
          onResult: (text) {
            setState(() {
              _textController.text = text;
            });
          },
          localeId: _sourceLanguage,
        );
      } catch (e) {
        setState(() => _isListening = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Speech error: $e')),
          );
        }
      }
    }
  }

  Future<void> _translate() async {
    if (_textController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter text to translate')),
      );
      return;
    }

    // Check and download models if needed
    final translationService = TranslationService();

    try {
      final sourceDownloaded =
          await translationService.isModelDownloaded(_sourceLanguage);
      final targetDownloaded =
          await translationService.isModelDownloaded(_targetLanguage);

      final modelsToDownload = <String>[];
      if (!sourceDownloaded) modelsToDownload.add(_sourceLanguage);
      if (!targetDownloaded) modelsToDownload.add(_targetLanguage);

      if (modelsToDownload.isNotEmpty && mounted) {
        // Ask user to download
        final shouldDownload = await _showDownloadDialog(modelsToDownload);
        if (shouldDownload != true) {
          translationService.dispose();
          return;
        }

        // Download models
        for (final lang in modelsToDownload) {
          if (mounted) {
            await _downloadModelWithProgress(lang);
          }
        }
      }

      translationService.dispose();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
      return;
    }

    // Proceed with translation
    if (mounted) {
      context.read<TranslationBloc>().add(
            TranslateText(
              text: _textController.text,
              fromLang: _sourceLanguage,
              toLang: _targetLanguage,
            ),
          );
    }
  }

  Future<bool?> _showDownloadDialog(List<String> languages) {
    final totalSize = languages.length * 25;

    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.download, color: Colors.blue),
            SizedBox(width: 12),
            Text('Download Required'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Translation requires language models:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...languages.map((lang) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Text(_getLanguageFlag(lang),
                          style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Text(_languages[lang]!),
                      const Spacer(),
                      const Text('~25 MB',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline,
                      size: 16, color: Colors.blue.shade700),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Total: ~$totalSize MB • Works offline after download',
                      style:
                          TextStyle(fontSize: 12, color: Colors.blue.shade700),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Later'),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.download, size: 18),
            label: const Text('Download Now'),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadModelWithProgress(String languageCode) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Row(
            children: [
              Text(_getLanguageFlag(languageCode),
                  style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(child: Text('Downloading ${_languages[languageCode]}')),
            ],
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('This may take a minute...'),
              SizedBox(height: 8),
              Text(
                'Please keep the app open',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );

    try {
      final translationService = TranslationService();
      await translationService.downloadModel(languageCode);
      translationService.dispose();

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Text('${_languages[languageCode]} downloaded!'),
              ],
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to download: $e'),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: () => _downloadModelWithProgress(languageCode),
            ),
          ),
        );
      }
      rethrow;
    }
  }

  void _swapLanguages() {
    setState(() {
      final temp = _sourceLanguage;
      _sourceLanguage = _targetLanguage;
      _targetLanguage = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Translate'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.pushNamed(context, '/history');
            },
            tooltip: 'History',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
            tooltip: 'Manage Models',
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // TTS Button
          if (_translatedText.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: FloatingActionButton(
                heroTag: 'tts',
                mini: true,
                onPressed: _isSpeaking ? null : _speakTranslation,
                tooltip: 'Speak Translation',
                child: Icon(
                    _isSpeaking ? Icons.volume_up : Icons.volume_up_outlined),
              ),
            ),
          // STT Button
          FloatingActionButton(
            heroTag: 'stt',
            onPressed: _toggleListening,
            backgroundColor: _isListening ? Colors.red : null,
            tooltip: 'Voice Input',
            child: Icon(_isListening ? Icons.mic : Icons.mic_none),
          ),
        ],
      ),
      body: BlocConsumer<TranslationBloc, TranslationState>(
        listener: (context, state) {
          if (state is TranslationSuccess) {
            setState(() {
              _translatedText = state.translatedText;
            });
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Language selector
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildLanguageDropdown(
                              value: _sourceLanguage,
                              label: 'From',
                              onChanged: (value) {
                                setState(() => _sourceLanguage = value!);
                              },
                            ),
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8.0),
                            child: IconButton(
                              icon: const Icon(Icons.swap_horiz, size: 32),
                              onPressed: _swapLanguages,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                          Expanded(
                            child: _buildLanguageDropdown(
                              value: _targetLanguage,
                              label: 'To',
                              onChanged: (value) {
                                setState(() => _targetLanguage = value!);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Input
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _languages[_sourceLanguage]!,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              if (_textController.text.isNotEmpty)
                                IconButton(
                                  icon: const Icon(Icons.clear, size: 20),
                                  onPressed: () {
                                    setState(() => _textController.clear());
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _textController,
                            maxLines: 5,
                            decoration: const InputDecoration(
                              hintText: 'Enter text to translate...',
                              border: InputBorder.none,
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Translate button
                  ElevatedButton.icon(
                    onPressed: state is TranslationLoading ? null : _translate,
                    icon: state is TranslationLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.translate),
                    label: Text(
                      state is TranslationLoading
                          ? 'Translating...'
                          : 'Translate',
                      style: const TextStyle(fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Result
                  if (state is TranslationSuccess) ...[
                    Card(
                      elevation: 2,
                      color:
                          Theme.of(context).primaryColor.withValues(alpha: 0.1),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _languages[_targetLanguage]!,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.copy, size: 20),
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Copied!'),
                                        duration: Duration(seconds: 1),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SelectableText(
                              state.translatedText,
                              style: const TextStyle(fontSize: 16, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  if (state is TranslationError) ...[
                    Card(
                      elevation: 2,
                      color: Colors.red.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.error_outline, color: Colors.red),
                                SizedBox(width: 12),
                                Text(
                                  'Translation Error',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(state.message),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLanguageDropdown({
    required String value,
    required String label,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade400),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              items: _languages.entries.map((entry) {
                return DropdownMenuItem(
                  value: entry.key,
                  child: Row(
                    children: [
                      Text(_getLanguageFlag(entry.key),
                          style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Flexible(
                          child: Text(entry.value,
                              overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  String _getLanguageFlag(String code) {
    const flags = {
      'en': '🇬🇧',
      'vi': '🇻🇳',
      'zh': '🇨🇳',
      'ja': '🇯🇵',
      'ko': '🇰🇷',
      'es': '🇪🇸',
      'fr': '🇫🇷',
      'de': '🇩🇪',
      'it': '🇮🇹',
      'pt': '🇵🇹',
      'ru': '🇷🇺',
      'ar': '🇸🇦',
      'hi': '🇮🇳',
      'th': '🇹🇭',
      'id': '🇮🇩',
    };
    return flags[code] ?? '🌐';
  }
}
