import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'presentation/routes/app_routes.dart';
import 'presentation/bloc/ocr/ocr_bloc.dart';
import 'presentation/bloc/translation/translation_bloc.dart';
import 'presentation/bloc/pdf/pdf_bloc.dart';
import 'data/services/ocr_service.dart';
import 'data/services/translation_service.dart';
import 'data/services/translation_history_service.dart';
import 'data/services/pdf_manager.dart';
import 'core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const UniScanApp());
}

class UniScanApp extends StatefulWidget {
  const UniScanApp({super.key});

  @override
  State<UniScanApp> createState() => UniScanAppState();

  // Global key to access state from anywhere
  static UniScanAppState? of(BuildContext context) {
    return context.findAncestorStateOfType<UniScanAppState>();
  }
}

class UniScanAppState extends State<UniScanApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final darkMode = prefs.getBool('dark_mode') ?? false;
    setState(() {
      _themeMode = darkMode ? ThemeMode.dark : ThemeMode.light;
    });
  }

  // Method to toggle theme
  void toggleTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', isDark);
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => OCRBloc(ocrService: OCRService()),
        ),
        BlocProvider(
          create: (context) => TranslationBloc(
            translationService: TranslationService(),
            historyService: TranslationHistoryService(),
          ),
        ),
        BlocProvider(
          create: (context) => PDFBloc(pdfManager: PDFManager()),
        ),
      ],
      child: MaterialApp(
        title: 'UniScan',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: _themeMode,
        onGenerateRoute: AppRoutes.generateRoute,
        initialRoute: AppRoutes.home,
      ),
    );
  }
}
