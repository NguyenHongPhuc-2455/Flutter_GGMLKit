import 'dart:io';

import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

import 'package:pdf/widgets.dart' as pw;

class ScanDocumentScreen extends StatefulWidget {
  const ScanDocumentScreen({super.key});

  @override
  State<ScanDocumentScreen> createState() => _ScanDocumentScreenState();
}

class _ScanDocumentScreenState extends State<ScanDocumentScreen> {
  final List<File> _scannedImages = [];
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Thêm ảnh vào danh sách và tự động cuộn đến trang mới
  void _addImage(File image) {
    setState(() {
      _scannedImages.add(image);
      // Automatically scroll to the new page
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pageController.hasClients) {
          _pageController.animateToPage(
            _scannedImages.length - 1,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      });
    });
  }

  // Xóa ảnh khỏi danh sách tại vị trí chỉ định
  void _removeImage(int index) {
    setState(() {
      _scannedImages.removeAt(index);
      if (_currentPage >= _scannedImages.length && _scannedImages.isNotEmpty) {
        _currentPage = _scannedImages.length - 1;
      }
    });
  }

  // Lưu tất cả ảnh đã quét vào thư viện ảnh của thiết bị
  Future<void> _saveToGallery() async {
    if (_scannedImages.isEmpty) return;

    try {
      // Request access permission
      final hasAccess = await Gal.hasAccess();
      if (!hasAccess) {
        await Gal.requestAccess();
      }

      for (var image in _scannedImages) {
        // Sử dụng thư viện: gal
        await Gal.putImage(image.path);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Images saved to gallery successfully!'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to save images: $e')));
      }
    }
  }

  // Lưu các ảnh đã quét thành một file PDF
  Future<void> _saveAsPdf() async {
    if (_scannedImages.isEmpty) return;

    String? fileName = await showDialog<String>(
      context: context,
      builder: (context) {
        String name = '';
        return AlertDialog(
          title: const Text('Save as PDF'),
          content: TextField(
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Enter file name',
              suffixText: '.pdf',
            ),
            onChanged: (value) => name = value,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, name),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (fileName == null || fileName.trim().isEmpty) return;

    try {
      // Sử dụng thư viện: pdf
      final pdf = pw.Document();

      for (var image in _scannedImages) {
        final imageFile = pw.MemoryImage(image.readAsBytesSync());

        pdf.addPage(
          pw.Page(
            build: (pw.Context context) {
              return pw.Center(child: pw.Image(imageFile));
            },
          ),
        );
      }

      Directory? directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download');
      } else {
        // Sử dụng thư viện: path_provider
        directory = await getApplicationDocumentsDirectory();
      }

      if (!await directory.exists()) {
        directory = await getApplicationDocumentsDirectory();
      }

      final path = '${directory.path}/$fileName.pdf';
      final file = File(path);

      if (await file.exists()) {
        if (mounted) {
          bool overwrite = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('File Exists'),
                  content: const Text(
                    'This file already exists. Do you want to overwrite it?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('No'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Yes'),
                    ),
                  ],
                ),
              ) ??
              false;

          if (!overwrite) return;
        }
      }

      await file.writeAsBytes(await pdf.save());

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('PDF saved to $path')));
      }

      // Sử dụng thư viện: open_file
      await OpenFile.open(file.path);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to save PDF: $e')));
      }
    }
  }

  // Chọn ảnh từ thư viện ảnh của thiết bị
  Future<void> _pickImage() async {
    // Sử dụng thư viện: image_picker
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      _addImage(File(image.path));
    }
  }

  // Mở máy quét tài liệu (sử dụng camera)
  Future<void> _openScanner() async {
    try {
      final options = DocumentScannerOptions(
        mode: ScannerMode.full,
        isGalleryImport: false,
        pageLimit: 100,
      );

      // Sử dụng thư viện: google_mlkit_document_scanner
      final scanner = DocumentScanner(options: options);
      final result = await scanner.scanDocument();

      final pictures = result.images;

      if (pictures.isNotEmpty) {
        for (var picture in pictures) {
          _addImage(File(picture));
        }
      }
    } on PlatformException catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Scanner Error: ${e.message}")));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("An unexpected error occurred: ${e.toString()}"),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text(
          'Scan Document',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (_scannedImages.isNotEmpty) ...[
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _removeImage(_currentPage),
              tooltip: 'Delete Page',
            ),
            IconButton(
              icon: const Icon(Icons.save_alt),
              onPressed: _saveToGallery,
              tooltip: 'Save to Gallery',
            ),
            IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: _saveAsPdf,
              tooltip: 'Save as PDF',
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _scannedImages.isEmpty
                ? _buildEmptyState()
                : _buildImagePreview(),
          ),
          _buildBottomControlPanel(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.document_scanner_outlined,
            size: 100,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No documents scanned yet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start by picking an image or scanning a document',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: PageView.builder(
              controller: _pageController,
              itemCount: _scannedImages.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemBuilder: (context, index) {
                return InteractiveViewer(
                  minScale: 0.1,
                  maxScale: 4.0,
                  child: Image.file(_scannedImages[index], fit: BoxFit.contain),
                );
              },
            ),
          ),
        ),
        Positioned(
          bottom: 32,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Page ${_currentPage + 1} / ${_scannedImages.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomControlPanel() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.image_outlined),
              label: const Text('Pick Image'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.grey[200],
                foregroundColor: Colors.black87,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _openScanner,
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Scan Camera'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
