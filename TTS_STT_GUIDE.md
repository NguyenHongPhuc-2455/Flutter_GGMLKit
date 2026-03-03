# UniScan - TTS & STT Implementation Guide

## 🎤 Text-to-Speech (TTS) & Speech-to-Text (STT)

### Packages Required:
```yaml
dependencies:
  # Text to Speech
  flutter_tts: ^4.0.2
  
  # Speech to Text
  speech_to_text: ^7.0.0
  permission_handler: ^11.3.0  # Already added
```

### 1. TTS Service
**File:** `lib/data/services/tts_service.dart`

```dart
import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  final FlutterTts _flutterTts = FlutterTts();
  
  Future<void> initialize() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
  }
  
  Future<void> speak(String text) async {
    await _flutterTts.speak(text);
  }
  
  Future<void> stop() async {
    await _flutterTts.stop();
  }
  
  void dispose() {
    _flutterTts.stop();
  }
}
```

### 2. STT Service
**File:** `lib/data/services/stt_service.dart`

```dart
import 'package:speech_to_text/speech_to_text.dart';

class STTService {
  final SpeechToText _speech = SpeechToText();
  bool _isListening = false;
  
  Future<bool> initialize() async {
    return await _speech.initialize();
  }
  
  Future<void> startListening(Function(String) onResult) async {
    if (!_isListening) {
      _isListening = true;
      await _speech.listen(
        onResult: (result) {
          onResult(result.recognizedWords);
        },
      );
    }
  }
  
  Future<void> stopListening() async {
    if (_isListening) {
      _isListening = false;
      await _speech.stop();
    }
  }
  
  bool get isListening => _isListening;
}
```

### 3. Add to Translation Page

**Update:** `lib/presentation/pages/translation_page.dart`

Add floating action buttons:
```dart
floatingActionButton: Column(
  mainAxisAlignment: MainAxisAlignment.end,
  children: [
    // TTS Button
    FloatingActionButton(
      heroTag: 'tts',
      onPressed: () => _speakTranslation(),
      child: Icon(Icons.volume_up),
      tooltip: 'Speak Translation',
    ),
    SizedBox(height: 16),
    // STT Button
    FloatingActionButton(
      heroTag: 'stt',
      onPressed: () => _startListening(),
      child: Icon(_isListening ? Icons.mic : Icons.mic_none),
      backgroundColor: _isListening ? Colors.red : null,
      tooltip: 'Voice Input',
    ),
  ],
),
```

### 4. Quick Implementation Steps

1. **Add packages:**
```bash
flutter pub add flutter_tts speech_to_text
```

2. **Add permissions** (Android):
`android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
<uses-permission android:name="android.permission.INTERNET"/>
```

3. **Create services** (copy code above)

4. **Integrate in Translation Page:**
- Add TTS/STT buttons
- Add methods to handle speak/listen
- Update UI to show listening state

### 5. Where to Add TTS/STT

**Best locations:**
1. ✅ **Translation Page** - Speak translated text, voice input
2. ✅ **OCR Result Page** - Speak recognized text
3. ✅ **History Page** - Speak saved translations

### 6. UI Enhancements

**Translation Page with TTS/STT:**
- Microphone button for voice input
- Speaker button to read translation
- Visual feedback when listening
- Stop button when speaking

Would you like me to implement TTS & STT now?
