import 'dart:io';
import 'package:camera/camera.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'package:opencv_dart/opencv_dart.dart' as cv;
import 'package:flutter/material.dart' show debugPrint, Size;
import 'dart:ui' as ui;

import '../models/hand_data.dart';
import '../utils/hand_gesture_processor.dart';
import '../utils/image_utils.dart';

export '../models/hand_data.dart';

class HandDetectionService {
  bool _isInitialized = false;
  final HandGestureProcessor _gestureProcessor = HandGestureProcessor();
  Interpreter? _landmarkInterpreter;

  static const int _inputSize = 224;
  int _sensorOrientation = 0;

  Future<void> initialize(int sensorOrientation) async {
    _sensorOrientation = sensorOrientation;
    try {
      // Load gesture classifier model
      await _gestureProcessor.loadModel();

      // Configure interpreter options with GPU acceleration
      final options = InterpreterOptions();
      bool gpuEnabled = false;

      try {
        if (Platform.isAndroid) {
          options.addDelegate(GpuDelegateV2());
          gpuEnabled = true;
          debugPrint('✅ GPU Delegate (Android) enabled');
        } else if (Platform.isIOS) {
          options.addDelegate(GpuDelegate());
          gpuEnabled = true;
          debugPrint('✅ GPU Delegate (iOS) enabled');
        }
      } catch (gpuError) {
        debugPrint('⚠️  GPU Delegate not available, using CPU: $gpuError');
        // Continue with CPU - no need to throw
      }

      // Load hand landmark detection model
      try {
        _landmarkInterpreter = await Interpreter.fromAsset(
          'assets/models/hand_landmark_full.tflite',
          options: options,
        );

        // Log model information
        debugPrint('✅ Hand Landmark Model loaded successfully');
        debugPrint(
            '   Input shape: ${_landmarkInterpreter!.getInputTensor(0).shape}');
        debugPrint(
            '   Output tensors: ${_landmarkInterpreter!.getOutputTensors().length}');
        debugPrint(
            '   GPU acceleration: ${gpuEnabled ? "Enabled" : "Disabled (CPU)"}');

        // Verify expected input size matches model
        final inputShape = _landmarkInterpreter!.getInputTensor(0).shape;
        if (inputShape[1] != _inputSize || inputShape[2] != _inputSize) {
          debugPrint('⚠️  WARNING: Model input size mismatch!');
          debugPrint('   Expected: $_inputSize x $_inputSize');
          debugPrint('   Actual: ${inputShape[1]} x ${inputShape[2]}');
        }

        _isInitialized = true;
      } catch (e) {
        debugPrint('❌ Failed to load Hand Landmark Model: $e');
        debugPrint(
            '   Make sure "assets/models/hand_landmark_full.tflite" exists');
        _isInitialized = false;
      }
    } catch (e) {
      debugPrint('❌ Initialization Error: $e');
      _isInitialized = false;
    }
  }

  Future<List<HandData>> detectHands(CameraImage cameraImage) async {
    if (!_isInitialized || _landmarkInterpreter == null) return [];

    try {
      // 1. Get RGB Image
      final img.Image? image = ImageUtils.convertYUV420ToImage(cameraImage);
      if (image == null) return [];

      // 2. OpenCV Processing
      final mat = cv.Mat.fromList(
          image.height, image.width, cv.MatType.CV_8UC3, image.toUint8List());

      // Rotate
      cv.Mat rotated = mat;
      if (Platform.isAndroid) {
        if (_sensorOrientation == 270) {
          rotated = cv.rotate(mat, cv.ROTATE_90_COUNTERCLOCKWISE);
        } else if (_sensorOrientation == 90) {
          rotated = cv.rotate(mat, cv.ROTATE_90_CLOCKWISE);
        }
      }

      // 3. Mirror Flip (Fixes handedness issue)
      final flipped = cv.flip(rotated, 1);

      // 4. Center Crop
      // We want a square crop from the center
      final int h = flipped.rows;
      final int w = flipped.cols;
      final int size = (w < h) ? w : h;

      final int x = (w - size) ~/ 2;
      final int y = (h - size) ~/ 2;

      // Crop logic
      final rect = cv.Rect(x, y, size, size);
      final cropped = flipped.region(rect);

      // Resize crop to model input
      final resized = cv.resize(cropped, (_inputSize, _inputSize));

      final inputBytes = resized.data;

      // 5. Normalize [0, 1]
      final input = List.generate(
          1,
          (i) => List.generate(
              _inputSize,
              (y) => List.generate(_inputSize, (x) {
                    final idx = (y * _inputSize + x) * 3;
                    if (idx + 2 >= inputBytes.length) return [0.0, 0.0, 0.0];
                    final r = inputBytes[idx];
                    final g = inputBytes[idx + 1];
                    final b = inputBytes[idx + 2];
                    return [r / 255.0, g / 255.0, b / 255.0];
                  })));

      // 6. Inference
      final outputLandmarks = List.generate(1, (_) => List.filled(63, 0.0));
      final outputScore = List.generate(1, (_) => List.filled(1, 0.0));
      final outputs = {0: outputLandmarks, 1: outputScore};

      _landmarkInterpreter!.runForMultipleInputs([input], outputs);

      // Validate outputs
      if (outputScore.isEmpty || outputScore[0].isEmpty) {
        return [];
      }

      final score = outputScore[0][0];

      // Lowered threshold from 0.7 to 0.4 (matching React reference project's 0.5)
      // Reference projects use 0.5-0.7, we start with 0.4 for better detection
      const double minConfidence = 0.4;

      if (score < minConfidence) {
        // Silent rejection - no log to avoid spam
        return [];
      }

      // Only log successful detections
      debugPrint(
          '✅ Hand detected with ${(score * 100).toStringAsFixed(1)}% confidence');

      // 7. Map Landmarks back
      if (outputLandmarks.isEmpty || outputLandmarks[0].isEmpty) {
        return [];
      }

      final landmarksRaw = outputLandmarks[0];

      // Safety check for data length
      if (landmarksRaw.length < 63) {
        debugPrint(
            '⚠️  Invalid landmarks data: expected 63, got ${landmarksRaw.length}');
        return [];
      }

      final landmarks = <Landmark>[];

      for (int i = 0; i < 21; i++) {
        final idx = i * 3;
        if (idx + 2 >= landmarksRaw.length) break;

        double lx = (landmarksRaw[idx] as num).toDouble();
        double ly = (landmarksRaw[idx + 1] as num).toDouble();
        double lz = (landmarksRaw[idx + 2] as num).toDouble();

        // Convert to pixel relative to Crop
        double px = lx * size;
        double py = ly * size;

        // Add offset (x, y) of the crop
        double fullX = px + x;
        double fullY = py + y;

        // Normalize relative to Full Flipped Image
        // Note: Painter expects relative coordinates 0-1
        landmarks.add(Landmark(
          x: fullX / w,
          y: fullY / h,
          z: lz,
        ));
      }

      // Bounding Box
      double minX = 1.0, minY = 1.0, maxX = 0.0, maxY = 0.0;
      for (final lm in landmarks) {
        if (lm.x < minX) minX = lm.x;
        if (lm.x > maxX) maxX = lm.x;
        if (lm.y < minY) minY = lm.y;
        if (lm.y > maxY) maxY = lm.y;
      }

      // Determine handedness based on landmark positions
      // Reference: MediaPipe Hands provides handedness in multi_handedness
      // Since we're using TFLite directly, we estimate based on geometry
      // Wrist (0) vs Thumb tip (4) x-position
      final wristX = landmarks[0].x;
      final thumbTipX = landmarks[4].x;

      // If thumb is to the right of wrist, it's likely a right hand (in mirrored view)
      // After mirror flip, this logic determines handedness
      Handedness handedness = Handedness.unknown;
      if ((thumbTipX - wristX).abs() > 0.05) {
        // Significant difference
        if (thumbTipX < wristX) {
          handedness = Handedness.right;
        } else {
          handedness = Handedness.left;
        }
      }

      return [
        HandData(
          confidence: score,
          landmarks: landmarks,
          boundingBox: ui.Rect.fromLTRB(minX, minY, maxX, maxY),
          handedness: handedness,
        )
      ];
    } catch (e) {
      // Silent error - expected when no hand is present
      // debugPrint('Detection Error: $e');
      return [];
    }
  }

  Future<GestureType> recognizeGesture(HandData hand) async {
    if (hand.landmarks.isEmpty) return GestureType.none;
    final label = await _gestureProcessor.processLandmarks(
      hand.landmarks,
      const Size(640, 480),
    );
    switch (label) {
      case 'Open':
        return GestureType.openPalm;
      case 'Close': // Updated from 'Closed'
        return GestureType.closedFist;
      case 'Pointer': // Updated from 'Pointing'
        return GestureType.pointing;
      case 'OK': // New gesture
        return GestureType.thumbsUp; // Reusing thumbsUp for OK gesture
      default:
        return GestureType.none;
    }
  }

  String getGestureDescription(GestureType gesture) {
    switch (gesture) {
      case GestureType.openPalm:
        return 'Open Palm';
      case GestureType.closedFist:
        return 'Closed Fist';
      case GestureType.pointing:
        return 'Pointing';
      default:
        return 'No gesture detected';
    }
  }

  String getGestureEmoji(GestureType gesture) {
    switch (gesture) {
      case GestureType.openPalm:
        return '✋';
      case GestureType.closedFist:
        return '✊';
      case GestureType.pointing:
        return '👉';
      default:
        return '❓';
    }
  }

  bool get isInitialized => _isInitialized;

  void dispose() {
    _gestureProcessor.dispose();
    _landmarkInterpreter?.close();
    _isInitialized = false;
  }
}

class HandDetectionException implements Exception {
  final String message;
  HandDetectionException(this.message);
  @override
  String toString() => 'HandDetectionException: $message';
}
