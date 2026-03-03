import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'dart:io';
import 'dart:ui' show Rect;
import 'package:path_provider/path_provider.dart';

class PDFService {
  /// Create PDF from images
  Future<String> createPDF({
    required List<File> images,
    required String outputPath,
    String? password,
  }) async {
    try {
      final PdfDocument document = PdfDocument();

      for (final imageFile in images) {
        final bytes = await imageFile.readAsBytes();
        final page = document.pages.add();
        final PdfBitmap image = PdfBitmap(bytes);
        page.graphics.drawImage(
          image,
          Rect.fromLTWH(
              0, 0, page.getClientSize().width, page.getClientSize().height),
        );
      }

      if (password != null && password.isNotEmpty) {
        document.security.userPassword = password;
        document.security.ownerPassword = password;
      }

      final List<int> pdfBytes = await document.save();
      document.dispose();

      final file = File(outputPath);
      await file.writeAsBytes(pdfBytes);

      return outputPath;
    } catch (e) {
      throw PDFException('Failed to create PDF: ${e.toString()}');
    }
  }

  /// Create PDF from text
  Future<String> createPDFFromText(String text, String fileName) async {
    try {
      // Validate text
      if (text.isEmpty || text.trim().isEmpty) {
        throw PDFException('Cannot create PDF from empty text');
      }

      // Create PDF document
      final PdfDocument document = PdfDocument();
      final page = document.pages.add();

      // Clean text - keep only printable ASCII and basic whitespace
      final cleanText = text
          .replaceAll(RegExp(r'[^\x20-\x7E\n\r\t]'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();

      if (cleanText.isEmpty) {
        throw PDFException('Text contains no valid characters');
      }

      // Set up text formatting
      final PdfFont font = PdfStandardFont(PdfFontFamily.helvetica, 12);

      // Draw text with simple layout
      page.graphics.drawString(
        cleanText,
        font,
        bounds: Rect.fromLTWH(
          20,
          20,
          page.getClientSize().width - 40,
          page.getClientSize().height - 40,
        ),
        format: PdfStringFormat(
          lineAlignment: PdfVerticalAlignment.top,
          alignment: PdfTextAlignment.left,
        ),
      );

      // Save document
      final List<int> pdfBytes = await document.save();
      document.dispose();

      // Get downloads directory
      Directory directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download');
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      final filePath = '${directory.path}/$fileName.pdf';
      final file = File(filePath);
      await file.writeAsBytes(pdfBytes);

      return filePath;
    } catch (e) {
      throw PDFException('Failed to create PDF from text: ${e.toString()}');
    }
  }

  /// Compress PDF
  Future<String> compressPDF(String inputPath, String outputPath) async {
    try {
      final file = File(inputPath);
      final bytes = await file.readAsBytes();
      final document = PdfDocument(inputBytes: bytes);
      document.compressionLevel = PdfCompressionLevel.best;
      final compressedBytes = await document.save();
      document.dispose();
      final outputFile = File(outputPath);
      await outputFile.writeAsBytes(compressedBytes);
      return outputPath;
    } catch (e) {
      throw PDFException('Failed to compress PDF: ${e.toString()}');
    }
  }
}

class PDFException implements Exception {
  final String message;
  PDFException(this.message);

  @override
  String toString() => 'PDFException: $message';
}
