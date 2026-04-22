import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bathroom_ai/core/storage/storage_service.dart';
import 'package:bathroom_ai/core/theme/app_theme.dart';
import 'package:bathroom_ai/features/splash/splash_screen.dart';
import 'package:bathroom_ai/src/constant.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Storage
  await StorageService().init();

  // Initialize RevenueCat
  try {
    await initRevenueCat();
  } catch (e) {
    debugPrint('❌ RevenueCat init error: $e');
  }

  // Set System UI Overlay Style (Transparent Status Bar)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const BathroomAIApp());
}

class BathroomAIApp extends StatefulWidget {
  const BathroomAIApp({super.key});

  static void toggleTheme(BuildContext context) {
    context.findAncestorStateOfType<_BathroomAIAppState>()?.toggleTheme();
  }

  @override
  State<BathroomAIApp> createState() => _BathroomAIAppState();
}

class _BathroomAIAppState extends State<BathroomAIApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  void _loadTheme() {
    final isDark = StorageService().getBool(StorageService.keyThemeMode) ?? false;
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  void toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
      StorageService().setBool(StorageService.keyThemeMode, _themeMode == ThemeMode.dark);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bathroom AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: const SplashScreen(),
    );
  }
}
