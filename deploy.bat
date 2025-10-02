@echo off
echo Building Flutter web app...
flutter build web

if %ERRORLEVEL% EQU 0 (
    echo Build successful!
    echo To deploy to Firebase Hosting, run:
    echo firebase deploy --only hosting
    echo.
    echo Make sure you have:
    echo 1. Firebase CLI installed: npm install -g firebase-tools
    echo 2. Logged in: firebase login
    echo 3. Initialized project: firebase init
) else (
    echo Build failed!
)