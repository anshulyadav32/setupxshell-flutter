# SetupXShell - Flutter Firebase App

A clean Flutter application ready for Firebase integration.

## 🚀 Quick Start

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Configure Firebase
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase for your project
flutterfire configure
```

### 3. Run the App
```bash
# Web
flutter run -d chrome

# Mobile
flutter run -d ios    # or android
```

## 📱 Features

- Email/Password Authentication
- Phone Number Authentication with SMS
- Google Sign-In
- Email OTP (Passwordless Login)
- Real-time Messaging
- Progressive Web App (PWA)

## 🔧 Project Structure

```
lib/
├── main.dart                 # App entry point
├── firebase_options.dart     # Firebase configuration
├── services/
│   └── firebase_service.dart # Firebase service wrapper
└── pages/
    ├── login_page.dart       # Login page
    ├── signup_page.dart      # Registration page
    ├── otp_verification_page.dart # OTP verification
    └── home_page.dart        # Main app interface
```

## 🔥 Firebase Setup

1. Create a Firebase project at https://console.firebase.google.com
2. Run `flutterfire configure` to set up the project
3. Enable Authentication methods in Firebase Console
4. Set up Realtime Database (optional)

## 📦 Dependencies

- `firebase_core` - Firebase core functionality
- `firebase_auth` - Authentication
- `firebase_database` - Realtime Database
- `cloud_firestore` - Cloud Firestore
- `google_sign_in` - Google authentication
- `country_code_picker` - Phone number country selection
- `pinput` - OTP input widget

## 🚀 Deployment

### Web Deployment
```bash
flutter build web
firebase deploy --only hosting
```

### Mobile Deployment
```bash
# Android
flutter build apk

# iOS
flutter build ios
```

## 📄 License

This project is open source and available under the MIT License.