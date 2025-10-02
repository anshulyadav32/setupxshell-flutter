import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class PlatformUtils {
  static bool get isWindows => !kIsWeb && Platform.isWindows;
  static bool get isAndroid => !kIsWeb && Platform.isAndroid;
  static bool get isWeb => kIsWeb;
  static bool get isMobile => isAndroid || (isWeb && _isMobileWeb);
  static bool get isDesktop => isWindows || (isWeb && !_isMobileWeb);

  static bool _isMobileWeb = false;

  static void setMobileWeb(bool isMobile) {
    _isMobileWeb = isMobile;
  }

  static String get platformName {
    if (isWeb) return 'Web';
    if (isWindows) return 'Windows';
    if (isAndroid) return 'Android';
    return 'Unknown';
  }

  static Color get platformColor {
    if (isWeb) return const Color(0xFF4285F4); // Google Blue
    if (isWindows) return const Color(0xFF0078D4); // Microsoft Blue
    if (isAndroid) return const Color(0xFF4CAF50); // Android Green
    return const Color(0xFF6366F1); // Default
  }

  static IconData get platformIcon {
    if (isWeb) return Icons.web;
    if (isWindows) return Icons.desktop_windows;
    if (isAndroid) return Icons.android;
    return Icons.device_unknown;
  }

  static EdgeInsets get platformPadding {
    if (isMobile) {
      return const EdgeInsets.all(16.0);
    } else if (isDesktop) {
      return const EdgeInsets.all(32.0);
    }
    return const EdgeInsets.all(24.0);
  }

  static double get platformBorderRadius {
    if (isAndroid) return 8.0; // Material Design
    if (isWindows) return 4.0; // Windows style
    return 12.0; // Web/Default
  }

  static bool get supportsHapticFeedback {
    return isAndroid || (isWeb && _isMobileWeb);
  }

  static bool get supportsKeyboardShortcuts {
    return isDesktop;
  }

  static bool get supportsTouchGestures {
    return isMobile;
  }
}
