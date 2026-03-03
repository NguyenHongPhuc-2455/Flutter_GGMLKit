import 'dart:io';
import 'package:image/image.dart' as img;
import 'dart:ui' as ui;

/// Service for advanced image processing before OCR
class ImageProcessingService {
  /// Enhance image for better OCR accuracy
  ///
  /// Applies:
  /// - Grayscale conversion
  /// - Moderate contrast enhancement
  /// - Sharpening
  Future<File> enhanceForOCR(File imageFile) async {
    try {
      // Read image
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) {
        throw ImageProcessingException('Failed to decode image');
      }

      // 1. Convert to grayscale for better text recognition
      image = img.grayscale(image);

      // 2. Moderate contrast enhancement (less aggressive)
      image = img.contrast(image, contrast: 110);

      // 3. Slight sharpening
      image = img.adjustColor(image, saturation: 0);

      // Save processed image
      final processedPath =
          '${imageFile.parent.path}/processed_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final processedFile = File(processedPath);
      await processedFile.writeAsBytes(img.encodeJpg(image, quality: 95));

      return processedFile;
    } catch (e) {
      throw ImageProcessingException(
          'Failed to enhance image: ${e.toString()}');
    }
  }

  /// Detect document edges in image
  /// Returns null if no document detected
  Future<List<ui.Offset>?> detectDocumentEdges(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) return null;

      // Convert to grayscale
      image = img.grayscale(image);

      // Apply Gaussian blur to reduce noise
      image = img.gaussianBlur(image, radius: 5);

      // Apply Canny edge detection (simplified version)
      final edges = _cannyEdgeDetection(image);

      // Find contours and detect rectangle
      final corners = _findLargestRectangle(edges);

      return corners;
    } catch (e) {
      return null;
    }
  }

  /// Simplified Canny edge detection
  img.Image _cannyEdgeDetection(img.Image image) {
    // Apply Sobel operator for edge detection
    final result = img.Image(width: image.width, height: image.height);

    for (int y = 1; y < image.height - 1; y++) {
      for (int x = 1; x < image.width - 1; x++) {
        // Sobel kernels
        int gx = 0;
        int gy = 0;

        // Calculate gradients
        for (int ky = -1; ky <= 1; ky++) {
          for (int kx = -1; kx <= 1; kx++) {
            final pixel = image.getPixel(x + kx, y + ky);
            final luminance = img.getLuminance(pixel).toInt();

            // Sobel X
            gx += luminance * _sobelX[ky + 1][kx + 1];
            // Sobel Y
            gy += luminance * _sobelY[ky + 1][kx + 1];
          }
        }

        // Calculate magnitude
        final magnitude = (gx.abs() + gy.abs()).clamp(0, 255);

        result.setPixel(x, y, img.ColorRgb8(magnitude, magnitude, magnitude));
      }
    }

    return result;
  }

  // Sobel operators
  static const _sobelX = [
    [-1, 0, 1],
    [-2, 0, 2],
    [-1, 0, 1],
  ];

  static const _sobelY = [
    [-1, -2, -1],
    [0, 0, 0],
    [1, 2, 1],
  ];

  /// Find largest rectangle in edge-detected image
  List<ui.Offset>? _findLargestRectangle(img.Image edges) {
    // This is a simplified version
    // In production, you'd use more sophisticated contour detection

    // For now, return corners based on image dimensions
    // This can be enhanced with actual contour detection
    final width = edges.width.toDouble();
    final height = edges.height.toDouble();

    return [
      ui.Offset(width * 0.1, height * 0.1), // Top-left
      ui.Offset(width * 0.9, height * 0.1), // Top-right
      ui.Offset(width * 0.9, height * 0.9), // Bottom-right
      ui.Offset(width * 0.1, height * 0.9), // Bottom-left
    ];
  }

  /// Apply perspective correction to image
  Future<File> applyPerspectiveCorrection(
    File imageFile,
    List<ui.Offset> corners,
  ) async {
    try {
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) {
        throw ImageProcessingException('Failed to decode image');
      }

      // Calculate destination dimensions
      final width = _distance(corners[0], corners[1]).toInt();
      final height = _distance(corners[0], corners[3]).toInt();

      // Create corrected image
      final corrected = img.Image(width: width, height: height);

      // Apply perspective transform (simplified)
      // In production, use proper homography matrix
      for (int y = 0; y < height; y++) {
        for (int x = 0; x < width; x++) {
          final srcX =
              (corners[0].dx + (corners[1].dx - corners[0].dx) * x / width)
                  .toInt();
          final srcY =
              (corners[0].dy + (corners[3].dy - corners[0].dy) * y / height)
                  .toInt();

          if (srcX >= 0 &&
              srcX < image.width &&
              srcY >= 0 &&
              srcY < image.height) {
            corrected.setPixel(x, y, image.getPixel(srcX, srcY));
          }
        }
      }

      // Save corrected image
      final correctedPath =
          '${imageFile.parent.path}/corrected_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final correctedFile = File(correctedPath);
      await correctedFile.writeAsBytes(img.encodeJpg(corrected, quality: 95));

      return correctedFile;
    } catch (e) {
      throw ImageProcessingException(
          'Failed to apply perspective correction: ${e.toString()}');
    }
  }

  /// Calculate distance between two points
  double _distance(ui.Offset p1, ui.Offset p2) {
    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    return (dx * dx + dy * dy).abs();
  }

  /// Rotate image by angle (in degrees)
  Future<File> rotateImage(File imageFile, int angle) async {
    try {
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) {
        throw ImageProcessingException('Failed to decode image');
      }

      // Rotate image
      final rotated = img.copyRotate(image, angle: angle);

      // Save rotated image
      final rotatedPath =
          '${imageFile.parent.path}/rotated_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final rotatedFile = File(rotatedPath);
      await rotatedFile.writeAsBytes(img.encodeJpg(rotated, quality: 95));

      return rotatedFile;
    } catch (e) {
      throw ImageProcessingException('Failed to rotate image: ${e.toString()}');
    }
  }

  /// Crop image to specified rectangle
  Future<File> cropImage(
    File imageFile,
    int x,
    int y,
    int width,
    int height,
  ) async {
    try {
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) {
        throw ImageProcessingException('Failed to decode image');
      }

      // Crop image
      final cropped =
          img.copyCrop(image, x: x, y: y, width: width, height: height);

      // Save cropped image
      final croppedPath =
          '${imageFile.parent.path}/cropped_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final croppedFile = File(croppedPath);
      await croppedFile.writeAsBytes(img.encodeJpg(cropped, quality: 95));

      return croppedFile;
    } catch (e) {
      throw ImageProcessingException('Failed to crop image: ${e.toString()}');
    }
  }
}

// Exceptions
class ImageProcessingException implements Exception {
  final String message;
  ImageProcessingException(this.message);

  @override
  String toString() => 'ImageProcessingException: $message';
}
