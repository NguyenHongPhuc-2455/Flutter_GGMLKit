import 'package:flutter/material.dart';
import '../pages/home_page.dart';
import '../pages/camera_scanner_page.dart';
import '../pages/camera_translate_page.dart';
import '../pages/ocr_result_page.dart';
import '../pages/translation_page.dart';
import '../pages/pdf_list_page.dart';
import '../pages/translation_history_page.dart';
import '../pages/settings_page.dart';
import '../pages/hand_gesture_page.dart';
import '../pages/initial_setup_page.dart';
import '../pages/mlkit_document_scanner_page.dart';
import '../pages/scan_document_screen.dart';

class AppRoutes {
  static const String home = '/';
  static const String camera = '/camera';
  static const String cameraTranslate = '/camera-translate';
  static const String ocrResult = '/ocr-result';
  static const String translation = '/translation';
  static const String pdfList = '/pdf-list';
  static const String history = '/history';
  static const String settings = '/settings';
  static const String handGesture = '/hand-gesture';
  static const String initialSetup = '/initial-setup';
  static const String mlkitScanner = '/mlkit-scanner';
  static const String scanDocument = '/scan-document';

  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    if (routeSettings.name == home) {
      return MaterialPageRoute(builder: (_) => const HomePage());
    } else if (routeSettings.name == camera) {
      return MaterialPageRoute(builder: (_) => const CameraScannerPage());
    } else if (routeSettings.name == cameraTranslate) {
      return MaterialPageRoute(builder: (_) => const CameraTranslatePage());
    } else if (routeSettings.name == ocrResult) {
      return MaterialPageRoute(builder: (_) => const OCRResultPage());
    } else if (routeSettings.name == translation) {
      final initialText = routeSettings.arguments as String?;
      return MaterialPageRoute(
        builder: (_) => TranslationPage(initialText: initialText),
      );
    } else if (routeSettings.name == pdfList) {
      return MaterialPageRoute(builder: (_) => const PDFListPage());
    } else if (routeSettings.name == history) {
      return MaterialPageRoute(
        builder: (_) => const TranslationHistoryPage(),
      );
    } else if (routeSettings.name == settings) {
      return MaterialPageRoute(builder: (_) => const SettingsPage());
    } else if (routeSettings.name == handGesture) {
      return MaterialPageRoute(builder: (_) => const HandGesturePage());
    } else if (routeSettings.name == initialSetup) {
      return MaterialPageRoute(builder: (_) => const InitialSetupPage());
    } else if (routeSettings.name == mlkitScanner) {
      return MaterialPageRoute(
          builder: (_) => const MLKitDocumentScannerPage());
    } else if (routeSettings.name == scanDocument) {
      return MaterialPageRoute(builder: (_) => const ScanDocumentScreen());
    } else {
      return MaterialPageRoute(
        builder: (_) => Scaffold(
          body: Center(child: Text('Route not found: ${routeSettings.name}')),
        ),
      );
    }
  }
}
