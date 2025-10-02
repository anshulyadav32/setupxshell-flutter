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
    apiKey: 'AIzaSyCv744HJpa3qYDeM0OMO5s0ZchJHxGOjFU',
    appId: '1:737070472513:web:312bcb8029f8876d1215c0',
    messagingSenderId: '737070472513',
    projectId: 'setup-x-shell-flutter',
    authDomain: 'setup-x-shell-flutter.firebaseapp.com',
    storageBucket: 'setup-x-shell-flutter.firebasestorage.app',
    measurementId: 'G-V4HNV6P6L0',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCv744HJpa3qYDeM0OMO5s0ZchJHxGOjFU',
    appId: '1:737070472513:android:312bcb8029f8876d1215c0',
    messagingSenderId: '737070472513',
    projectId: 'setup-x-shell-flutter',
    storageBucket: 'setup-x-shell-flutter.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCv744HJpa3qYDeM0OMO5s0ZchJHxGOjFU',
    appId: '1:737070472513:ios:312bcb8029f8876d1215c0',
    messagingSenderId: '737070472513',
    projectId: 'setup-x-shell-flutter',
    storageBucket: 'setup-x-shell-flutter.firebasestorage.app',
    iosBundleId: 'com.example.setupxshell',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCv744HJpa3qYDeM0OMO5s0ZchJHxGOjFU',
    appId: '1:737070472513:ios:312bcb8029f8876d1215c0',
    messagingSenderId: '737070472513',
    projectId: 'setup-x-shell-flutter',
    storageBucket: 'setup-x-shell-flutter.firebasestorage.app',
    iosBundleId: 'com.example.setupxshell',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCv744HJpa3qYDeM0OMO5s0ZchJHxGOjFU',
    appId: '1:737070472513:web:312bcb8029f8876d1215c0',
    messagingSenderId: '737070472513',
    projectId: 'setup-x-shell-flutter',
    authDomain: 'setup-x-shell-flutter.firebaseapp.com',
    storageBucket: 'setup-x-shell-flutter.firebasestorage.app',
    measurementId: 'G-V4HNV6P6L0',
  );
}