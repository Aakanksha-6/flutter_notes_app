import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

// Firebase imports — only used if available
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

/// Tracks whether Firebase was successfully initialized.
bool isFirebaseAvailable = false;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Try to init Firebase — if it fails (e.g. unconfigured platform or
  // network issue), the app runs in local-only mode.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    isFirebaseAvailable = true;
    debugPrint('✅ Firebase initialized');
  } on UnsupportedError catch (e) {
    // Platform not configured for Firebase — expected on Android/iOS/macOS
    // until `flutterfire configure` is run.
    isFirebaseAvailable = false;
    debugPrint('⚠️ Firebase not configured for this platform: $e');
  } catch (e) {
    // Any other init error (network, bad config, etc.)
    isFirebaseAvailable = false;
    debugPrint('⚠️ Firebase unavailable – running in local-only mode: $e');
  }

  runApp(const DailyNotesApp());
}

class DailyNotesApp extends StatefulWidget {
  const DailyNotesApp({super.key});

  @override
  State<DailyNotesApp> createState() => _DailyNotesAppState();
}

class _DailyNotesAppState extends State<DailyNotesApp> {
  bool _isDark = true;

  void _toggleTheme() => setState(() => _isDark = !_isDark);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daily Notes',
      debugShowCheckedModeBanner: false,
      theme: _isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
      home: HomeScreen(toggleTheme: _toggleTheme),
    );
  }
}