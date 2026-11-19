import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/vault_screen.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  // Гарантирует инициализацию нативных каналов до вызова SharedPreferences перед runApp()
  WidgetsFlutterBinding.ensureInitialized();

  // Предзагружаем SharedPreferences синхронно до отрисовки первого кадра
  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);
  final initialDarkMode = storage.getDarkMode();

  runApp(
    MyApp(
      storage: storage,
      initialDarkMode: initialDarkMode,
    ),
  );
}

class MyApp extends StatefulWidget {
  final StorageService storage;
  final bool initialDarkMode;

  const MyApp({
    super.key,
    required this.storage,
    required this.initialDarkMode,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool _isDarkMode;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.initialDarkMode;
  }

  Future<void> _toggleTheme(bool value) async {
    setState(() {
      _isDarkMode = value;
    });
    await widget.storage.setDarkMode(value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offline-First Notes & Settings Vault',
      debugShowCheckedModeBanner: false,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF02569B),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF02569B),
        brightness: Brightness.dark,
      ),
      home: VaultScreen(
        storage: widget.storage,
        isDarkMode: _isDarkMode,
        onThemeChanged: _toggleTheme,
      ),
    );
  }
}