import 'dart:math' as math;
import 'package:flutter/widgets.dart'; // For Size
import 'package:tflite_flutter/tflite_flutter.dart';
import '../models/hand_data.dart';

class HandGestureProcessor {
  Interpreter? _interpreter;
  // Labels must match the model's output classes
  // Model: hand-gesture-recognition-mediapipe keypoint_classifier
  final List<String> _labels = ['Open', 'Close', 'Pointer', 'OK'];

  bool get isInitialized => _interpreter != null;

  /// Load the classification model
  Future<void> loadModel() async {
    try {
      final options = InterpreterOptions();
      // Load model from assets
      // Note: This model file needs to be downloaded from:
      // https://github.com/Kazuhito00/hand-gesture-recognition-using-mediapipe
      // File: model/keypoint_classifier/keypoint_classifier.tflite
      _interpreter = await Interpreter.fromAsset(
        'assets/models/key_point_classifier.tflite',
        options: options,
      );
      debugPrint('✅ Gesture Classifier Model loaded successfully');
    } catch (e) {
      debugPrint('❌ Error loading gesture model: $e');
      debugPrint(
          '⚠️  Model file "models/key_point_classifier.tflite" not found');
      debugPrint('⚠️  Using rule-based fallback classifier (less accurate)');
      _interpreter = null; // Explicitly set to null for fallback
    }
  }

  /// Process landmarks and predict gesture
  /// Ported from useKeyPointClassifier.ts
  Future<String> processLandmarks(
    List<Landmark> landmarks,
    Size imageSize,
  ) async {
    if (landmarks.isEmpty) return 'None';

    // 1. Convert to simple list [x, y] scaled to image
    // Note: Our Landmark model is normalized (0-1), converting to pixel coords
    final landmarkList = _calcLandmarkList(landmarks, imageSize);

    // 2. Preprocess (relative coords, normalize)
    final preProcessedList = _preProcessLandmark(landmarkList);

    // 3. Classify
    if (_interpreter != null) {
      // Use TFLite model
      return _runInference(preProcessedList);
    } else {
      // Fallback: Rule-based
      return _ruleBasedClassifier(landmarks);
    }
  }

  /// Convert landmarks to pixel coordinates
  List<List<double>> _calcLandmarkList(
    List<Landmark> landmarks,
    Size imageSize,
  ) {
    final width = imageSize.width;
    final height = imageSize.height;

    return landmarks.map((l) {
      // Clamp to image bounds
      final x = math.min((l.x * width).floorToDouble(), width - 1);
      final y = math.min((l.y * height).floorToDouble(), height - 1);
      return [x, y];
    }).toList();
  }

  /// Preprocess landmarks: Relative coordinates and normalization
  /// Ported from preProcessLandmark in JS
  List<double> _preProcessLandmark(List<List<double>> landmarkList) {
    if (landmarkList.isEmpty) return [];

    // Clone list (Dart passes by reference, but we map new lists anyway)
    // Deep copy not strictly needed if we build new list
    final List<List<double>> tempLandmarkList =
        landmarkList.map((e) => List<double>.from(e)).toList();

    double baseX = 0;
    double baseY = 0;

    // Convert to relative coordinates
    for (int i = 0; i < tempLandmarkList.length; i++) {
      if (i == 0) {
        baseX = tempLandmarkList[i][0];
        baseY = tempLandmarkList[i][1];
      }

      tempLandmarkList[i][0] = tempLandmarkList[i][0] - baseX;
      tempLandmarkList[i][1] = tempLandmarkList[i][1] - baseY;
    }

    // Flatten to 1D list
    final List<double> flattenedList =
        tempLandmarkList.expand((e) => e).toList();

    // Normalize
    double maxValue = 0;
    for (final value in flattenedList) {
      final abs = value.abs();
      if (abs > maxValue) maxValue = abs;
    }

    if (maxValue > 0) {
      for (int i = 0; i < flattenedList.length; i++) {
        flattenedList[i] = flattenedList[i] / maxValue;
      }
    }

    return flattenedList;
  }

  /// Run TFLite inference
  String _runInference(List<double> preProcessedData) {
    if (_interpreter == null) return 'None';

    try {
      // Input tensor: [1, 42] (21 points * 2 coords)
      final input = [preProcessedData];

      // Output tensor: [1, 3] (probabilities for Open, Closed, Pointing)
      final output = List.filled(1 * 3, 0.0).reshape([1, 3]);

      _interpreter!.run(input, output);

      // ArgMax
      final result = output[0] as List<double>;
      int maxIndex = 0;
      double maxVal = result[0];

      for (int i = 1; i < result.length; i++) {
        if (result[i] > maxVal) {
          maxVal = result[i];
          maxIndex = i;
        }
      }

      if (maxIndex < _labels.length) {
        return _labels[maxIndex];
      }
      return 'Unknown';
    } catch (e) {
      debugPrint('Inference error: $e');
      return 'Error';
    }
  }

  /// Fallback rule-based classifier if model not loaded
  String _ruleBasedClassifier(List<Landmark> landmarks) {
    if (landmarks.length < 21) return 'Unknown';

    // MediaPipe Hand Landmarks:
    // 0: Wrist
    // 1-4: Thumb (1=CMC, 2=MCP, 3=IP, 4=Tip)
    // 5-8: Index (5=MCP, 6=PIP, 7=DIP, 8=Tip)
    // 9-12: Middle (9=MCP, 10=PIP, 11=DIP, 12=Tip)
    // 13-16: Ring (13=MCP, 14=PIP, 15=DIP, 16=Tip)
    // 17-20: Pinky (17=MCP, 18=PIP, 19=DIP, 20=Tip)

    final wrist = landmarks[0];

    // Finger tips
    final thumbTip = landmarks[4];
    final indexTip = landmarks[8];
    final middleTip = landmarks[12];
    final ringTip = landmarks[16];
    final pinkyTip = landmarks[20];

    // Finger PIPs (middle joints)
    final thumbPip = landmarks[3];
    final indexPip = landmarks[6];
    final middlePip = landmarks[10];
    final ringPip = landmarks[14];
    final pinkyPip = landmarks[18];

    // Finger MCPs (knuckles)
    final indexMcp = landmarks[5];
    final middleMcp = landmarks[9];
    final ringMcp = landmarks[13];
    final pinkyMcp = landmarks[17];

    // Calculate palm size for dynamic threshold
    final palmSize = _dist(wrist, indexMcp);

    if (palmSize < 0.01) {
      debugPrint('⚠️  Palm too small, invalid detection');
      return 'Unknown';
    }

    // Check if each finger is extended
    // A finger is extended if: tip is further from wrist than PIP joint
    bool isFingerExtended(Landmark tip, Landmark pip, Landmark mcp) {
      final tipDist = _dist(tip, wrist);
      final pipDist = _dist(pip, wrist);
      final mcpDist = _dist(mcp, wrist);

      // Tip should be significantly further than PIP
      // and PIP should be further than MCP (for most fingers)
      return tipDist > pipDist * 1.1 && tipDist > mcpDist * 1.3;
    }

    // Special check for thumb (different anatomy)
    bool isThumbExtended() {
      final tipDist = _dist(thumbTip, wrist);
      final pipDist = _dist(thumbPip, wrist);
      // Thumb extends sideways, so use different threshold
      return tipDist > pipDist * 1.15;
    }

    bool thumbOpen = isThumbExtended();
    bool indexOpen = isFingerExtended(indexTip, indexPip, indexMcp);
    bool middleOpen = isFingerExtended(middleTip, middlePip, middleMcp);
    bool ringOpen = isFingerExtended(ringTip, ringPip, ringMcp);
    bool pinkyOpen = isFingerExtended(pinkyTip, pinkyPip, pinkyMcp);

    // Gesture Classification
    // Open Palm: All fingers extended
    if (thumbOpen && indexOpen && middleOpen && ringOpen && pinkyOpen) {
      return 'Open';
    }

    // Closed Fist: All fingers curled
    if (!thumbOpen && !indexOpen && !middleOpen && !ringOpen && !pinkyOpen) {
      return 'Close';
    }

    // Pointing: Only index extended
    if (indexOpen && !middleOpen && !ringOpen && !pinkyOpen) {
      return 'Pointer';
    }

    // OK sign: Thumb and index forming circle (both curled), others extended
    // Simplified: thumb curled, index curled, others extended
    if (!thumbOpen && !indexOpen && middleOpen && ringOpen && pinkyOpen) {
      return 'OK';
    }

    return 'Unknown';
  }

  double _dist(Landmark p1, Landmark p2) {
    return math.sqrt(math.pow(p1.x - p2.x, 2) + math.pow(p1.y - p2.y, 2));
  }

  void dispose() {
    _interpreter?.close();
  }
}
