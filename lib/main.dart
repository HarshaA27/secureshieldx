import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'core/config/env_config.dart';
import 'core/theme/theme.dart';
import 'router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EnvConfig.loadEnvFile();
  try {
    await Firebase.initializeApp();
    debugPrint('Firebase Core successfully initialized.');
  } catch (e) {
    debugPrint('Firebase Core initialization notice: $e');
  }
  runApp(const SecureShieldApp());
}

class SecureShieldApp extends StatefulWidget {
  const SecureShieldApp({super.key});

  @override
  State<SecureShieldApp> createState() => _SecureShieldAppState();
}

class _SecureShieldAppState extends State<SecureShieldApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createRouter(
      onToggleTheme: _toggleTheme,
      currentThemeMode: _themeMode,
    );
  }

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SecureShield X',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      routerConfig: _router,
    );
  }
}
