import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';

/// Service for ML Kit Document Scanner
/// Provides automatic document edge detection, cropping, and enhancement
class DocumentScannerService {
  DocumentScanner? _documentScanner;

  /// Initialize the document scanner with custom options
  Future<void> initialize({
    int pageLimit = 5,
    bool enableGalleryImport = true,
    DocumentFormat documentFormat = DocumentFormat.pdf,
    ScannerMode scannerMode = ScannerMode.full,
  }) async {
    try {
      final options = DocumentScannerOptions(
        documentFormat: documentFormat,
        mode: scannerMode,
        pageLimit: pageLimit,
        isGalleryImport: enableGalleryImport,
      );

      _documentScanner = DocumentScanner(options: options);
      debugPrint('✅ Document Scanner initialized successfully');
    } catch (e) {
      debugPrint('❌ Error initializing Document Scanner: $e');
      rethrow;
    }
  }

  /// Scan documents using ML Kit Document Scanner
  /// Returns a DocumentScanningResult with scanned images
  Future<DocumentScanningResult?> scanDocument() async {
    if (_documentScanner == null) {
      await initialize();
    }

    try {
      debugPrint('📸 Starting document scan...');
      final result = await _documentScanner!.scanDocument();

      if (result.images.isNotEmpty) {
        debugPrint('✅ Document scan completed');
        debugPrint('   Pages scanned: ${result.images.length}');
        return result;
      } else {
        debugPrint('⚠️  Document scan cancelled by user');
        return null;
      }
    } catch (e) {
      debugPrint('❌ Error during document scan: $e');
      rethrow;
    }
  }

  /// Scan a single document page
  Future<File?> scanSinglePage() async {
    final result = await scanDocument();
    if (result != null && result.images.isNotEmpty) {
      return File(result.images.first);
    }
    return null;
  }

  /// Scan multiple pages and return as list of image files
  Future<List<File>> scanMultiplePages() async {
    final result = await scanDocument();
    if (result != null && result.images.isNotEmpty) {
      return result.images.map((path) => File(path)).toList();
    }
    return [];
  }

  /// Close and dispose resources
  void dispose() {
    _documentScanner?.close();
    _documentScanner = null;
    debugPrint('🗑️  Document Scanner disposed');
  }
}

/// Extension methods for DocumentScanningResult
extension DocumentScanningResultExtension on DocumentScanningResult {
  /// Check if scan has images
  bool get hasImages => images.isNotEmpty;

  /// Check if scan has PDF
  bool get hasPdf => pdf != null;

  /// Get number of scanned pages
  int get pageCount => images.length;

  /// Get first image path
  String? get firstImagePath => images.isNotEmpty ? images.first : null;

  /// Get all image files
  List<File> get imageFiles => images.map((path) => File(path)).toList();
}
