# 📱 UniScan - Smart Document Scanner

An open source, privacy-focused document scanner with offline AI!

**All AI models run on-device. No cloud dependency required.**

## ✨ Features

### Core Capabilities

- **📄 OCR** - Google ML Kit Text Recognition (on-device)
- **🌐 Offline Translation** - 100+ languages without internet
- **📱 PDF Generation** - Multi-page PDFs with encryption
- **✋ Hand Detection** - Gesture control (coming soon)
- **🎤 Speech-to-Text** - Voice input (coming soon)

### Privacy First

- 🔒 **100% On-Device Processing** - Your data never leaves your phone
- 💾 **Local Storage** - PDFs saved to Downloads folder
- 🔐 **No Cloud** - No servers, no tracking, no data collection

## 🚀 Quick Start

### Prerequisites

- Flutter 3.16+
- Dart 3.2+
- Android Studio (for Android development)

### Installation

1. **Clone the repository**
```bash
cd d:\Work-space\Flutter\UniScan\uniscan_app
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Run the app**
```bash
flutter run
```

### Build APK

```bash
flutter build apk --release
```

The APK will be available at: `build/app/outputs/flutter-apk/app-release.apk`

## 📦 Dependencies

### ML Kit & AI
- `google_mlkit_text_recognition` - OCR text recognition
- `google_mlkit_translation` - Offline translation
- `google_mlkit_hand_detection` - Hand gesture recognition

### Camera & Images
- `camera` - Camera access
- `image_picker` - Image selection
- `image` - Image processing

### PDF
- `syncfusion_flutter_pdf` - PDF generation
- `pdf` - PDF utilities

### State Management
- `flutter_bloc` - BLoC pattern
- `equatable` - Value equality

### Storage
- `shared_preferences` - Local key-value storage
- `path_provider` - File system paths
- `downloads_path_provider_28` - Downloads folder access

## 🏗️ Project Structure

```
lib/
├── core/
│   └── theme/
│       └── app_theme.dart
├── data/
│   ├── models/
│   │   ├── ocr_result.dart
│   │   ├── translation_history_item.dart
│   │   └── pdf_metadata.dart
│   └── services/
│       ├── ocr_service.dart
│       ├── translation_service.dart
│       ├── translation_history_service.dart
│       ├── pdf_service.dart
│       └── pdf_manager.dart
├── presentation/
│   ├── bloc/
│   │   ├── ocr/
│   │   ├── translation/
│   │   └── pdf/
│   ├── pages/
│   │   ├── home_page.dart
│   │   ├── camera_scanner_page.dart
│   │   ├── ocr_result_page.dart
│   │   ├── translation_page.dart
│   │   ├── pdf_list_page.dart
│   │   ├── translation_history_page.dart
│   │   └── settings_page.dart
│   └── routes/
│       └── app_routes.dart
└── main.dart
```

## 🎯 Usage

### 1. Scan Document
1. Tap "Scan Document" on home screen
2. Point camera at document
3. Tap capture button
4. View recognized text

### 2. Translate Text
1. Tap "Translate" on home screen
2. Enter or paste text
3. Select source and target languages
4. Tap "Translate"

**Note:** Translation models need to be downloaded on first use (requires internet).

### 3. View PDFs
1. Tap "My PDFs" on home screen
2. View all saved PDFs
3. Share or delete PDFs

### 4. View History
1. Tap "History" on home screen
2. View all past translations
3. Clear history if needed

## ⚙️ Configuration

### Android Permissions

The app requires the following permissions (already configured in AndroidManifest.xml):

- `CAMERA` - For document scanning
- `RECORD_AUDIO` - For speech-to-text
- `WRITE_EXTERNAL_STORAGE` - For saving PDFs
- `READ_EXTERNAL_STORAGE` - For reading images
- `INTERNET` - For downloading ML models (first time only)

## 🔧 Development

### Running Tests

```bash
flutter test
```

### Code Analysis

```bash
flutter analyze
```

### Format Code

```bash
flutter format .
```

## 📝 TODO

- [ ] Hand gesture control implementation
- [ ] Speech-to-text integration
- [ ] Text-to-speech integration
- [ ] PDF viewer
- [ ] Share functionality
- [ ] Model download manager
- [ ] iOS support

## 🐛 Known Issues

- Translation requires models to be downloaded first (needs internet)
- PDF viewer not yet implemented
- Share functionality not yet implemented

## 📄 License

MIT License - See LICENSE file for details

## 🙏 Acknowledgments

- **Google ML Kit** - On-device machine learning
- **Flutter** - Beautiful native apps
- **Syncfusion Flutter PDF** - PDF generation

---

**Made with ❤️ for privacy-conscious users**
