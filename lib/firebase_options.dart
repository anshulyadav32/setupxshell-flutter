// Firebase configuration placeholder
// This file will be generated when you configure Firebase
// Run: dart pub global run flutterfire_cli:flutterfire configure

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // Firebase configuration for Setup-X-Shell-Flutter project
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBkF3mGpY8vHdL9nQ2wX5cR7tE1sA9mK0p',
    appId: '1:123456789012:web:abcdef1234567890setup',
    messagingSenderId: '123456789012',
    projectId: 'setup-x-shell-flutter',
    authDomain: 'setup-x-shell-flutter.firebaseapp.com',
    storageBucket: 'setup-x-shell-flutter.appspot.com',
    measurementId: 'G-SETUPXSHELL01',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBkF3mGpY8vHdL9nQ2wX5cR7tE1sA9mK0p',
    appId: '1:123456789012:android:abcdef1234567890setup',
    messagingSenderId: '123456789012',
    projectId: 'setup-x-shell-flutter',
    storageBucket: 'setup-x-shell-flutter.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBkF3mGpY8vHdL9nQ2wX5cR7tE1sA9mK0p',
    appId: '1:123456789012:ios:abcdef1234567890setup',
    messagingSenderId: '123456789012',
    projectId: 'setup-x-shell-flutter',
    storageBucket: 'setup-x-shell-flutter.appspot.com',
    iosBundleId: 'com.example.setupxshell',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBkF3mGpY8vHdL9nQ2wX5cR7tE1sA9mK0p',
    appId: '1:123456789012:ios:abcdef1234567890setup',
    messagingSenderId: '123456789012',
    projectId: 'setup-x-shell-flutter',
    storageBucket: 'setup-x-shell-flutter.appspot.com',
    iosBundleId: 'com.example.setupxshell',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBkF3mGpY8vHdL9nQ2wX5cR7tE1sA9mK0p',
    appId: '1:123456789012:web:abcdef1234567890setup',
    messagingSenderId: '123456789012',
    projectId: 'setup-x-shell-flutter',
    authDomain: 'setup-x-shell-flutter.firebaseapp.com',
    storageBucket: 'setup-x-shell-flutter.appspot.com',
    measurementId: 'G-SETUPXSHELL01',
  );
}