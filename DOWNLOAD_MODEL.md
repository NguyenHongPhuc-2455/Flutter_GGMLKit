# Download Missing Model File

## ❌ Missing File: `key_point_classifier.tflite`

The hand gesture recognition feature requires the **gesture classifier model** which is currently missing from the project.

## 📥 How to Download

### Option 1: Download from Reference Project (Recommended)

1. **Visit the reference repository:**
   ```
   https://github.com/Kazuhito00/hand-gesture-recognition-using-mediapipe
   ```

2. **Download the model file:**
   - Navigate to: `model/keypoint_classifier/`
   - Download: `keypoint_classifier.tflite`

3. **Place in your project:**
   ```
   uniscan_app/
   └── assets/
       └── models/
           ├── hand_landmark_full.tflite  ✅ (Already exists)
           └── key_point_classifier.tflite  ❌ (Add this file here)
   ```

### Option 2: Train Your Own Model

If you want to customize the gestures:

1. **Collect training data** using the reference project's data collection tool
2. **Train the model** with your custom gestures
3. **Export as TFLite** format
4. **Place in** `assets/models/key_point_classifier.tflite`

## 📋 Model Specifications

### Input
- **Format:** Float32
- **Shape:** `[1, 42]`
- **Data:** 21 landmarks × 2 coordinates (x, y), normalized and relative to wrist

### Output
- **Format:** Float32
- **Shape:** `[1, 3]` (or more if you add custom gestures)
- **Classes:**
  - 0: Open Palm
  - 1: Closed Fist
  - 2: Pointing

### Preprocessing
The model expects landmarks to be:
1. Converted to relative coordinates (relative to wrist position)
2. Normalized by the maximum absolute value
3. Flattened to 1D array of 42 values

## 🔄 Current Fallback Behavior

**Without the model file:**
- ✅ Hand detection still works (using `hand_landmark_full.tflite`)
- ✅ Landmarks are still drawn on screen
- ⚠️  Gesture recognition uses **rule-based classifier** (less accurate)
- ⚠️  Limited to basic gestures: Open, Closed, Pointing

**With the model file:**
- ✅ More accurate gesture recognition
- ✅ Better handling of edge cases
- ✅ Consistent results across different hand orientations

## 🧪 Testing After Adding Model

1. **Clean and rebuild:**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

2. **Check logs** for successful model loading:
   ```
   ✅ Gesture Classifier Model loaded successfully
   ```

3. **Test gestures:**
   - Open palm (all fingers extended)
   - Closed fist (all fingers curled)
   - Pointing (only index finger extended)

## 📝 Notes

- The model file is **~300KB** in size
- It's a lightweight TFLite model optimized for mobile
- The model was trained on the MediaPipe hand landmarks
- You can add more gesture classes by retraining the model

## ⚠️ Important

Make sure to add the model file to your `pubspec.yaml` assets (already configured):

```yaml
flutter:
  assets:
    - assets/models/  # This includes all files in the models folder
```

## 🔗 References

- **MediaPipe Hand Landmark:** https://google.github.io/mediapipe/solutions/hands.html
- **Reference Implementation:** https://github.com/Kazuhito00/hand-gesture-recognition-using-mediapipe
- **TFLite Documentation:** https://www.tensorflow.org/lite
