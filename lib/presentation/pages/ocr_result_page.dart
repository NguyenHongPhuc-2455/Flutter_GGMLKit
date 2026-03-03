import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/ocr/ocr_bloc.dart';
import '../bloc/ocr/ocr_state.dart';
import '../bloc/pdf/pdf_bloc.dart';
import '../bloc/pdf/pdf_event.dart';
import '../bloc/pdf/pdf_state.dart';
import '../../data/models/ocr_result.dart';
import '../widgets/real_time_translation_widget.dart';

class OCRResultPage extends StatelessWidget {
  const OCRResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('OCR Result')),
      body: BlocBuilder<OCRBloc, OCRState>(
        builder: (context, state) {
          if (state is OCRLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Recognizing text...'),
                ],
              ),
            );
          } else if (state is OCRSuccess) {
            return _buildSuccessView(context, state.result);
          } else if (state is OCRError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${state.message}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
              ),
            );
          }

          return const Center(child: Text('No result yet'));
        },
      ),
    );
  }

  Widget _buildSuccessView(BuildContext context, OCRResult result) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Statistics Card
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        icon: Icons.check_circle,
                        label: 'Confidence',
                        value:
                            '${(result.confidence * 100).toStringAsFixed(0)}%',
                        color: Colors.green,
                      ),
                      _buildStatItem(
                        icon: Icons.language,
                        label: 'Language',
                        value: _getLanguageName(result.language),
                        color: Colors.blue,
                      ),
                      _buildStatItem(
                        icon: Icons.text_fields,
                        label: 'Words',
                        value: '${result.wordCount}',
                        color: Colors.orange,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Recognized text
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Recognized Text',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: result.text));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Text copied to clipboard'),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    result.text.isEmpty ? 'No text found' : result.text,
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Real-time Translation
          if (result.text.isNotEmpty)
            RealTimeTranslationWidget(
              sourceText: result.text,
              sourceLanguage: result.language,
            ),

          const SizedBox(height: 16),

          // Actions
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/translation',
                      arguments: result.text,
                    );
                  },
                  icon: const Icon(Icons.translate),
                  label: const Text('Translate'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: BlocConsumer<PDFBloc, PDFState>(
                  listener: (context, state) {
                    if (state is PDFCreated) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('PDF saved: ${state.pdfPath}'),
                          backgroundColor: Colors.green,
                          action: SnackBarAction(
                            label: 'View',
                            textColor: Colors.white,
                            onPressed: () {
                              Navigator.pushNamed(context, '/pdf-list');
                            },
                          ),
                        ),
                      );
                    } else if (state is PDFError) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error: ${state.message}'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  builder: (context, state) {
                    final isCreating = state is PDFCreating;

                    return ElevatedButton.icon(
                      onPressed: isCreating
                          ? null
                          : () {
                              // Create PDF from OCR text
                              context.read<PDFBloc>().add(
                                    CreatePDFFromText(
                                      text: result.text,
                                      fileName:
                                          'scan_${DateTime.now().millisecondsSinceEpoch}',
                                    ),
                                  );
                            },
                      icon: isCreating
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.picture_as_pdf),
                      label: Text(isCreating ? 'Creating...' : 'Save as PDF'),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  String _getLanguageName(String code) {
    const languageNames = {
      'en': 'English',
      'vi': 'Vietnamese',
      'zh': 'Chinese',
      'ja': 'Japanese',
      'ko': 'Korean',
      'fr': 'French',
      'de': 'German',
      'es': 'Spanish',
      'it': 'Italian',
      'pt': 'Portuguese',
    };
    return languageNames[code] ?? code.toUpperCase();
  }
}
