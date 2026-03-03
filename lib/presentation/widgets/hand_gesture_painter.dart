import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import '../../data/models/hand_data.dart';

class HandGesturePainter extends CustomPainter {
  final List<HandData> hands;
  final Size imageSize;
  final String? gestureName;
  final double fps;

  HandGesturePainter({
    required this.hands,
    required this.imageSize,
    this.gestureName,
    this.fps = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw comprehensive info overlay (matching Python reference)
    final infoLines = <String>[
      'FPS: ${fps.toStringAsFixed(1)}',
      'Hands: ${hands.length}',
    ];

    if (hands.isNotEmpty) {
      final hand = hands.first;
      final handednessStr = hand.handedness == Handedness.left
          ? 'Left'
          : hand.handedness == Handedness.right
              ? 'Right'
              : 'Unknown';
      infoLines.add('Handedness: $handednessStr');
      infoLines
          .add('Confidence: ${(hand.confidence * 100).toStringAsFixed(1)}%');
    }

    if (gestureName != null && gestureName!.isNotEmpty) {
      infoLines.add('Gesture: $gestureName');
    }

    // Draw info with background
    final textSpan = TextSpan(
      text: infoLines.join('\n'),
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.4,
        shadows: [
          Shadow(blurRadius: 4, color: Colors.black),
          Shadow(blurRadius: 8, color: Colors.black),
        ],
      ),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    // Background rectangle
    final bgRect = Rect.fromLTWH(
      8,
      36,
      textPainter.width + 16,
      textPainter.height + 12,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bgRect, const Radius.circular(8)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.6)
        ..style = PaintingStyle.fill,
    );

    textPainter.paint(canvas, const Offset(16, 42));

    if (hands.isEmpty) return;

    // Paint styles matching reference images exactly
    final paintConnector = Paint()
      ..color =
          const Color(0xFFFFEB3B) // Yellow lines (matching reference images)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final paintConnectorThick = Paint()
      ..color = Colors.black
      ..strokeWidth = 6.0 // Black outline for better visibility
      ..style = PaintingStyle.stroke;

    final paintLandmark = Paint()
      ..color =
          const Color(0xFF4CAF50) // Green dots (matching reference images)
      ..style = PaintingStyle.fill;

    final paintLandmarkOutline = Paint()
      ..color = Colors.white // White outline for green dots
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final paintBox = Paint()
      ..color = const Color(0xFF00BCD4) // Cyan bounding box
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // Hand Connections - Matching MediaPipe exactly
    // Reference: https://github.com/Kazuhito00/hand-gesture-recognition-using-mediapipe
    final connections = [
      // Thumb
      [2, 3], [3, 4],
      // Index finger
      [5, 6], [6, 7], [7, 8],
      // Middle finger
      [9, 10], [10, 11], [11, 12],
      // Ring finger
      [13, 14], [14, 15], [15, 16],
      // Pinky
      [17, 18], [18, 19], [19, 20],
      // Palm
      [0, 1], [1, 2], [2, 5], [5, 9], [9, 13], [13, 17], [17, 0],
    ];

    for (final hand in hands) {
      final landmarks = hand.landmarks;
      if (landmarks.isEmpty || landmarks.length < 21) continue;

      // Draw Connections with black outline (like Python reference)
      for (final pair in connections) {
        if (pair[0] < landmarks.length && pair[1] < landmarks.length) {
          final p1 = landmarks[pair[0]];
          final p2 = landmarks[pair[1]];

          final offset1 = Offset(p1.x * size.width, p1.y * size.height);
          final offset2 = Offset(p2.x * size.width, p2.y * size.height);

          // Draw black outline first
          canvas.drawLine(offset1, offset2, paintConnectorThick);
          // Draw cyan line on top
          canvas.drawLine(offset1, offset2, paintConnector);
        }
      }

      // Calculate Bounding Box
      double minX = double.infinity;
      double minY = double.infinity;
      double maxX = double.negativeInfinity;
      double maxY = double.negativeInfinity;

      for (final point in landmarks) {
        final x = point.x * size.width;
        final y = point.y * size.height;

        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
      }

      // Draw Landmarks with different sizes (matching reference images)
      for (int i = 0; i < landmarks.length; i++) {
        final point = landmarks[i];
        final x = point.x * size.width;
        final y = point.y * size.height;

        // Fingertips (4, 8, 12, 16, 20) and wrist (0) are larger
        final isFingertip = [4, 8, 12, 16, 20].contains(i);
        final isWrist = i == 0;
        final radius = isFingertip ? 6.0 : (isWrist ? 5.0 : 4.0);

        // Draw green circle with white outline (matching reference images)
        canvas.drawCircle(Offset(x, y), radius, paintLandmark);
        canvas.drawCircle(Offset(x, y), radius, paintLandmarkOutline);
      }

      // Draw Bounding Box
      final rect = ui.Rect.fromLTRB(minX, minY, maxX, maxY);
      canvas.drawRect(rect, paintBox);

      // Draw Handedness and Gesture Label (matching Python reference)
      final handednessText = hand.handedness == Handedness.left
          ? 'Left'
          : hand.handedness == Handedness.right
              ? 'Right'
              : 'Unknown';

      // Background for text (black rectangle)
      final textBgRect = ui.Rect.fromLTRB(minX, minY - 22, maxX, minY);
      canvas.drawRect(
          textBgRect,
          Paint()
            ..color = Colors.black
            ..style = PaintingStyle.fill);

      // Handedness + Gesture text
      String infoText = handednessText;
      if (gestureName != null && gestureName!.isNotEmpty) {
        infoText = '$handednessText: $gestureName';
      }

      final textSpan = TextSpan(
        text: infoText,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(minX + 5, minY - 18));
    }
  }

  @override
  bool shouldRepaint(covariant HandGesturePainter oldDelegate) {
    return oldDelegate.hands != hands ||
        oldDelegate.gestureName != gestureName ||
        oldDelegate.fps != fps;
  }
}
