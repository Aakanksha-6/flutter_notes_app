// File generated manually based on Firebase web config
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Platforms without a real Firebase configuration will throw an
/// [UnsupportedError] so the app can fall back to local-only mode gracefully.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        // TODO: Replace with real Android config from google-services.json
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for Android - '
          'run `flutterfire configure` to generate real credentials.',
        );
      case TargetPlatform.iOS:
        // TODO: Replace with real iOS config from GoogleService-Info.plist
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for iOS - '
          'run `flutterfire configure` to generate real credentials.',
        );
      case TargetPlatform.macOS:
        // TODO: Replace with real macOS config
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macOS - '
          'run `flutterfire configure` to generate real credentials.',
        );
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for Linux - '
          'run `flutterfire configure` to generate real credentials.',
        );
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for Fuchsia.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBlP8xNzGHgGeRwXNMvoiNXFWWlkgjwov0',
    appId: '1:7398064632:web:d950b9ebaeeb36caf0d60d',
    messagingSenderId: '7398064632',
    projectId: 'daily-notes-app-6cfbd',
    authDomain: 'daily-notes-app-6cfbd.firebaseapp.com',
    storageBucket: 'daily-notes-app-6cfbd.firebasestorage.app',
    measurementId: 'G-RELCN1MDVG',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBlP8xNzGHgGeRwXNMvoiNXFWWlkgjwov0',
    appId: '1:7398064632:web:d950b9ebaeeb36caf0d60d',
    messagingSenderId: '7398064632',
    projectId: 'daily-notes-app-6cfbd',
    authDomain: 'daily-notes-app-6cfbd.firebaseapp.com',
    storageBucket: 'daily-notes-app-6cfbd.firebasestorage.app',
    measurementId: 'G-RELCN1MDVG',
  );
}
