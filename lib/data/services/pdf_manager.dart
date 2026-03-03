import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:io';
import 'pdf_service.dart';
import '../models/pdf_metadata.dart';

class PDFManager {
  final pdfService = PDFService();
  static const String _key = 'pdf_files';

  /// Create PDF and save to Downloads
  Future<String> createAndSavePDF(List<File> images) async {
    // Get app documents directory (Android/iOS compatible)
    final appDir = await getApplicationDocumentsDirectory();

    // Create PDFs subdirectory
    final pdfDir = Directory('${appDir.path}/PDFs');
    if (!await pdfDir.exists()) {
      await pdfDir.create(recursive: true);
    }

    // Create unique filename
    final fileName = 'UniScan_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final pdfPath = '${pdfDir.path}/$fileName';

    // Create PDF
    await pdfService.createPDF(images: images, outputPath: pdfPath);

    // Save metadata
    await _savePDFMetadata(
      PDFMetadata(
        path: pdfPath,
        fileName: fileName,
        pageCount: images.length,
        createdAt: DateTime.now(),
      ),
    );

    return pdfPath;
  }

  /// Save PDF metadata to SharedPreferences
  Future<void> _savePDFMetadata(PDFMetadata metadata) async {
    final prefs = await SharedPreferences.getInstance();
    final metadataList = await getAllPDFMetadata();

    metadataList.insert(0, metadata);

    final jsonList = metadataList.map((m) => m.toJson()).toList();
    await prefs.setString(_key, json.encode(jsonList));
  }

  /// Get all PDF metadata
  Future<List<PDFMetadata>> getAllPDFMetadata() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);

    if (jsonString == null) return [];

    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((j) => PDFMetadata.fromJson(j)).toList();
  }

  /// Delete PDF
  Future<void> deletePDF(String path) async {
    // Delete file
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }

    // Remove metadata
    final prefs = await SharedPreferences.getInstance();
    final metadataList = await getAllPDFMetadata();
    metadataList.removeWhere((m) => m.path == path);

    final jsonList = metadataList.map((m) => m.toJson()).toList();
    await prefs.setString(_key, json.encode(jsonList));
  }
}
