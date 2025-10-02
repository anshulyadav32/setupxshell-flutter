import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';

class ResponsiveUtils {
  // Screen size breakpoints
  static const double mobileBreakpoint = 768;
  static const double tabletBreakpoint = 1024;
  static const double desktopBreakpoint = 1440;
  
  // Platform detection
  static bool get isWeb => !kIsWeb ? false : true;
  static bool get isAndroid => Platform.isAndroid;
  static bool get isWindows => Platform.isWindows;
  static bool get isMobile => isAndroid || isWeb;
  
  // Screen size detection
  static bool isMobileScreen(BuildContext context) {
    return MediaQuery.of(context).size.width < mobileBreakpoint;
  }
  
  static bool isTabletScreen(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= mobileBreakpoint && width < tabletBreakpoint;
  }
  
  static bool isDesktopScreen(BuildContext context) {
    return MediaQuery.of(context).size.width >= tabletBreakpoint;
  }
  
  static bool isLargeScreen(BuildContext context) {
    return MediaQuery.of(context).size.width >= desktopBreakpoint;
  }
  
  // Responsive padding
  static EdgeInsets getResponsivePadding(BuildContext context) {
    if (isMobileScreen(context)) {
      return const EdgeInsets.all(16.0);
    } else if (isTabletScreen(context)) {
      return const EdgeInsets.all(24.0);
    } else {
      return const EdgeInsets.all(32.0);
    }
  }
  
  // Responsive margin
  static EdgeInsets getResponsiveMargin(BuildContext context) {
    if (isMobileScreen(context)) {
      return const EdgeInsets.all(8.0);
    } else if (isTabletScreen(context)) {
      return const EdgeInsets.all(16.0);
    } else {
      return const EdgeInsets.all(24.0);
    }
  }
  
  // Responsive font size
  static double getResponsiveFontSize(BuildContext context, double baseFontSize) {
    final width = MediaQuery.of(context).size.width;
    if (width < mobileBreakpoint) {
      return baseFontSize * 0.9;
    } else if (width < tabletBreakpoint) {
      return baseFontSize;
    } else {
      return baseFontSize * 1.1;
    }
  }
  
  // Responsive icon size
  static double getResponsiveIconSize(BuildContext context, double baseIconSize) {
    final width = MediaQuery.of(context).size.width;
    if (width < mobileBreakpoint) {
      return baseIconSize * 0.8;
    } else if (width < tabletBreakpoint) {
      return baseIconSize;
    } else {
      return baseIconSize * 1.2;
    }
  }
  
  // Responsive card width
  static double getResponsiveCardWidth(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (isMobileScreen(context)) {
      return width - 32; // Full width minus padding
    } else if (isTabletScreen(context)) {
      return width * 0.8;
    } else {
      return width * 0.6;
    }
  }
  
  // Responsive grid columns
  static int getResponsiveGridColumns(BuildContext context) {
    if (isMobileScreen(context)) {
      return 1;
    } else if (isTabletScreen(context)) {
      return 2;
    } else {
      return 3;
    }
  }
  
  // Platform-specific adaptations
  static EdgeInsets getPlatformPadding(BuildContext context) {
    if (isAndroid) {
      return EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 16,
        right: 16,
        bottom: 16,
      );
    } else if (isWindows) {
      return const EdgeInsets.all(24.0);
    } else {
      return const EdgeInsets.all(16.0);
    }
  }
  
  // Responsive button size
  static Size getResponsiveButtonSize(BuildContext context) {
    if (isMobileScreen(context)) {
      return const Size(double.infinity, 48);
    } else if (isTabletScreen(context)) {
      return const Size(200, 52);
    } else {
      return const Size(250, 56);
    }
  }
  
  // Responsive spacing
  static double getResponsiveSpacing(BuildContext context, double baseSpacing) {
    if (isMobileScreen(context)) {
      return baseSpacing * 0.8;
    } else if (isTabletScreen(context)) {
      return baseSpacing;
    } else {
      return baseSpacing * 1.2;
    }
  }
  
  // Get responsive constraints
  static BoxConstraints getResponsiveConstraints(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (isMobileScreen(context)) {
      return BoxConstraints(
        maxWidth: width,
        minWidth: width * 0.9,
      );
    } else if (isTabletScreen(context)) {
      return BoxConstraints(
        maxWidth: width * 0.8,
        minWidth: width * 0.6,
      );
    } else {
      return BoxConstraints(
        maxWidth: width * 0.6,
        minWidth: width * 0.4,
      );
    }
  }
}
