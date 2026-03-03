# MediaPipe Hand Detection Integration Guide

## 📱 Current Implementation

The app currently uses a **demo/simulation** of hand gesture detection. To enable **real hand detection**, you need to integrate MediaPipe Hand Tracking model.

## 🎯 Integration Options

### Option 1: TensorFlow Lite + MediaPipe Model (Recommended)

#### Step 1: Download MediaPipe Hand Model
```bash
# Download from MediaPipe
wget https://storage.googleapis.com/mediapipe-models/hand_landmarker/hand_landmarker/float16/latest/hand_landmarker.task

# Or download manually from:
# https://developers.google.com/mediapipe/solutions/vision/hand_landmarker
```

#### Step 2: Add model to assets
```
assets/
  models/
    hand_landmarker.task
```

#### Step 3: Update pubspec.yaml
```yaml
flutter:
  assets:
    - assets/images/
    - assets/models/
```

#### Step 4: Update hand_detection_service.dart

Replace the mock implementation with real TFLite inference:

```dart
import 'package:tflite_flutter/tflite_flutter.dart';

class HandDetectionService {
  Interpreter? _interpreter;
  
  Future<void> initialize() async {
    _interpreter = await Interpreter.fromAsset('assets/models/hand_landmarker.task');
  }
  
  Future<List<HandData>> detectHands(CameraImage image) async {
    // 1. Convert CameraImage to input tensor
    // 2. Run inference
    // 3. Parse output landmarks
    // 4. Return HandData with real landmarks
  }
}
```

### Option 2: Google ML Kit (Simpler but less features)

```yaml
dependencies:
  google_mlkit_pose_detection: ^0.11.0
```

Note: ML Kit doesn't have dedicated hand detection, only pose detection.

### Option 3: Custom MediaPipe Flutter Plugin

Use community packages:
- `mediapipe_hands` (if available)
- Or create custom platform channels to native MediaPipe

## 🔧 Implementation Steps

### 1. Image Preprocessing

```dart
import 'package:image/image.dart' as img;

img.Image convertCameraImage(CameraImage image) {
  // Convert YUV420 to RGB
  // Resize to model input size (e.g., 224x224)
  // Normalize pixel values
}
```

### 2. Run Inference

```dart
Future<List<List<double>>> runInference(img.Image image) async {
  // Prepare input tensor
  var input = imageToByteListFloat32(image, 224);
  
  // Output: 21 landmarks × 3 coordinates (x, y, z)
  var output = List.filled(21 * 3, 0.0).reshape([21, 3]);
  
  // Run model
  _interpreter.run(input, output);
  
  return output;
}
```

### 3. Gesture Recognition

```dart
GestureType recognizeGesture(List<Landmark> landmarks) {
  // Analyze finger positions
  final thumbTip = landmarks[4];
  final indexTip = landmarks[8];
  final middleTip = landmarks[12];
  
  // Calculate angles and distances
  // Determine gesture based on finger states
  
  if (allFingersExtended(landmarks)) {
    return GestureType.openPalm;
  } else if (allFingersClosed(landmarks)) {
    return GestureType.closedFist;
  }
  // ... more gesture logic
}
```

## 📊 MediaPipe Hand Landmarks

MediaPipe provides 21 landmarks per hand:

```
0: WRIST
1-4: THUMB (CMC, MCP, IP, TIP)
5-8: INDEX (MCP, PIP, DIP, TIP)
9-12: MIDDLE (MCP, PIP, DIP, TIP)
13-16: RING (MCP, PIP, DIP, TIP)
17-20: PINKY (MCP, PIP, DIP, TIP)
```

## 🎨 Gesture Recognition Logic

### Thumbs Up
```dart
bool isThumbsUp(List<Landmark> landmarks) {
  final thumbTip = landmarks[4];
  final thumbIP = landmarks[3];
  final indexMCP = landmarks[5];
  
  // Thumb extended upward
  return thumbTip.y < thumbIP.y && 
         thumbTip.y < indexMCP.y &&
         allOtherFingersClosed(landmarks);
}
```

### Peace Sign
```dart
bool isPeaceSign(List<Landmark> landmarks) {
  final indexTip = landmarks[8];
  final middleTip = landmarks[12];
  final ringTip = landmarks[16];
  
  // Index and middle extended, others closed
  return isFingerExtended(landmarks, 1) &&  // Index
         isFingerExtended(landmarks, 2) &&  // Middle
         !isFingerExtended(landmarks, 3) && // Ring
         !isFingerExtended(landmarks, 4);   // Pinky
}
```

## 📦 Required Packages

```yaml
dependencies:
  tflite_flutter: ^0.10.4
  image: ^4.0.0
  camera: ^0.10.5
```

## 🚀 Performance Tips

1. **Reduce resolution**: Use `ResolutionPreset.medium` for camera
2. **Throttle detection**: Process every 3-5 frames, not every frame
3. **Use isolates**: Run inference in background isolate
4. **Cache interpreter**: Initialize once, reuse

## 📱 Testing

1. Test with different lighting conditions
2. Test with different hand sizes
3. Test with different backgrounds
4. Measure FPS and latency

## 🔗 Resources

- [MediaPipe Hand Landmarker](https://developers.google.com/mediapipe/solutions/vision/hand_landmarker)
- [TensorFlow Lite Flutter](https://pub.dev/packages/tflite_flutter)
- [MediaPipe Models](https://storage.googleapis.com/mediapipe-models/index.html)

## ⚠️ Current Limitations

The demo implementation:
- ✅ Shows UI/UX flow
- ✅ Demonstrates gesture types
- ✅ Camera integration
- ❌ No real hand detection
- ❌ Random gesture recognition

To enable real detection, follow the steps above!
