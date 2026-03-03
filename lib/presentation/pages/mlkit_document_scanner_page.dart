import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';
import '../../data/services/document_scanner_service.dart';

/// ML Kit Document Scanner Page
/// Uses Google ML Kit's Document Scanner for automatic edge detection
class MLKitDocumentScannerPage extends StatefulWidget {
  const MLKitDocumentScannerPage({super.key});

  @override
  State<MLKitDocumentScannerPage> createState() =>
      _MLKitDocumentScannerPageState();
}

class _MLKitDocumentScannerPageState extends State<MLKitDocumentScannerPage> {
  final DocumentScannerService _scannerService = DocumentScannerService();
  List<File> _scannedImages = [];
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _initializeScanner();
  }

  Future<void> _initializeScanner() async {
    try {
      await _scannerService.initialize(
        pageLimit: 10, // Allow up to 10 pages
        enableGalleryImport: true,
        scannerMode: ScannerMode.full, // Full mode with all features
      );
    } catch (e) {
      _showSnackBar('Failed to initialize scanner: $e', isError: true);
    }
  }

  Future<void> _startScan() async {
    try {
      setState(() => _isProcessing = true);

      final images = await _scannerService.scanMultiplePages();

      if (images.isNotEmpty) {
        setState(() {
          _scannedImages = images;
          _isProcessing = false;
        });
        _showSnackBar('✅ Scanned ${images.length} page(s)');
      } else {
        setState(() => _isProcessing = false);
        _showSnackBar('No pages scanned', isError: true);
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      _showSnackBar('Scan failed: $e', isError: true);
    }
  }

  Future<void> _processScannedImages() async {
    if (_scannedImages.isEmpty) {
      _showSnackBar('No images to process', isError: true);
      return;
    }

    // Simply navigate back with the scanned images
    // The calling page can handle the images
    if (mounted) {
      Navigator.pop(context, _scannedImages);
    }
  }

  void _clearScannedImages() {
    setState(() {
      _scannedImages.clear();
    });
    _showSnackBar('Cleared all scanned images');
  }

  void _removeImage(int index) {
    setState(() {
      _scannedImages.removeAt(index);
    });
    _showSnackBar('Removed image ${index + 1}');
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ML Kit Document Scanner'),
        backgroundColor: Colors.blueGrey.shade900,
        actions: [
          if (_scannedImages.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'Clear All',
              onPressed: _clearScannedImages,
            ),
        ],
      ),
      body: Stack(
        children: [
          // Main content
          _buildMainContent(),

          // Processing overlay
          if (_isProcessing) _buildProcessingOverlay(),
        ],
      ),
      floatingActionButton: _buildFloatingActionButtons(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildMainContent() {
    if (_scannedImages.isEmpty) {
      return _buildEmptyState();
    }
    return _buildScannedImagesList();
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.document_scanner,
            size: 120,
            color: Colors.blueGrey.shade300,
          ),
          const SizedBox(height: 24),
          Text(
            'No Documents Scanned',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey.shade700,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              'Tap the scan button below to start scanning documents with automatic edge detection',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.blueGrey.shade500,
              ),
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _startScan,
            icon: const Icon(Icons.document_scanner),
            label: const Text('Start Scanning'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueGrey.shade700,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 32,
                vertical: 16,
              ),
              textStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScannedImagesList() {
    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.blueGrey.shade50,
          child: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green.shade600),
              const SizedBox(width: 12),
              Text(
                '${_scannedImages.length} Page(s) Scanned',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        // Image grid
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.7,
            ),
            itemCount: _scannedImages.length,
            itemBuilder: (context, index) {
              return _buildImageCard(index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildImageCard(int index) {
    final image = _scannedImages[index];

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              image,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ),

          // Page number badge
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'Page ${index + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),

          // Delete button
          Positioned(
            top: 8,
            right: 8,
            child: IconButton(
              icon: const Icon(Icons.close),
              color: Colors.white,
              style: IconButton.styleFrom(
                backgroundColor: Colors.red.withValues(alpha: 0.8),
              ),
              onPressed: () => _removeImage(index),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButtons() {
    if (_scannedImages.isEmpty) {
      return FloatingActionButton.extended(
        onPressed: _startScan,
        icon: const Icon(Icons.document_scanner),
        label: const Text('Scan Document'),
        backgroundColor: Colors.blueGrey.shade700,
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Add more pages
        FloatingActionButton.extended(
          onPressed: _startScan,
          heroTag: 'scan_more',
          icon: const Icon(Icons.add),
          label: const Text('Scan More'),
          backgroundColor: Colors.blueGrey.shade600,
        ),

        // Process and continue
        FloatingActionButton.extended(
          onPressed: _processScannedImages,
          heroTag: 'process',
          icon: const Icon(Icons.check),
          label: const Text('Process & Continue'),
          backgroundColor: Colors.green.shade600,
        ),
      ],
    );
  }

  Widget _buildProcessingOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.7),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
            SizedBox(height: 24),
            Text(
              'Processing...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scannerService.dispose();
    super.dispose();
  }
}
