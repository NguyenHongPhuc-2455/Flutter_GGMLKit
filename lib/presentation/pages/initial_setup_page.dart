import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/services/translation_service.dart';

class InitialSetupPage extends StatefulWidget {
  const InitialSetupPage({super.key});

  @override
  State<InitialSetupPage> createState() => _InitialSetupPageState();
}

class _InitialSetupPageState extends State<InitialSetupPage> {
  final TranslationService _translationService = TranslationService();
  bool _isDownloading = false;
  String _currentLanguage = '';
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _checkAndDownloadEssentialModels();
  }

  Future<void> _checkAndDownloadEssentialModels() async {
    setState(() {
      _isDownloading = true;
    });

    // Essential languages to download
    final essentialLanguages = [
      {'code': 'en', 'name': 'English'},
      {'code': 'vi', 'name': 'Vietnamese'},
    ];

    for (int i = 0; i < essentialLanguages.length; i++) {
      final lang = essentialLanguages[i];

      setState(() {
        _currentLanguage = lang['name']!;
        _progress = (i + 1) / essentialLanguages.length;
      });

      try {
        // Check if already downloaded
        final isDownloaded =
            await _translationService.isModelDownloaded(lang['code']!);

        if (!isDownloaded) {
          // Download the model
          await _translationService.downloadModel(lang['code']!);
        }
      } catch (e) {
        // Continue even if one fails
        debugPrint('Failed to download ${lang['name']}: $e');
      }

      // Small delay for UI
      await Future.delayed(const Duration(milliseconds: 500));
    }

    setState(() {
      _isDownloading = false;
    });

    // Mark first launch as complete
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('first_launch', false);

    // Navigate to home after setup
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/');
    }
  }

  @override
  void dispose() {
    _translationService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              Image.asset(
                'assets/images/logo.png',
                height: 120,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 120,
                    width: 120,
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.document_scanner,
                      size: 60,
                      color: Colors.blue,
                    ),
                  );
                },
              ),

              const SizedBox(height: 32),

              const Text(
                'Welcome to UniScan',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E88E5),
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              const Text(
                'Setting up essential language models\nfor offline translation',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 48),

              if (_isDownloading) ...[
                // Progress indicator
                SizedBox(
                  width: 60,
                  height: 60,
                  child: CircularProgressIndicator(
                    strokeWidth: 6,
                    value: _progress,
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  'Downloading $_currentLanguage...',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  '${(_progress * 100).toInt()}% Complete',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ] else ...[
                const Icon(
                  Icons.check_circle,
                  size: 60,
                  color: Colors.green,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Setup Complete!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],

              const SizedBox(height: 48),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.blue.shade700,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'You can download more languages later in Settings',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
