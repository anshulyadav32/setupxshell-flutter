@echo off
echo Enabling Firebase Authentication...
echo.

echo 1. Email/Password Authentication
firebase auth:import --hash-algo=SCRYPT --rounds=8 --mem-cost=14 empty_users.json 2>nul

echo 2. Configuring Authentication providers...
echo.

echo ========================================
echo   FIREBASE AUTHENTICATION SETUP
echo ========================================
echo.
echo Your Firebase project is: setup-x-shell-flutter
echo.
echo MANUAL STEPS REQUIRED:
echo.
echo 1. Open Firebase Console: https://console.firebase.google.com
echo 2. Select your project: setup-x-shell-flutter
echo 3. Go to Authentication ^> Sign-in method
echo 4. Enable the following providers:
echo.
echo    ✅ Email/Password
echo       - Click Email/Password
echo       - Enable "Email/Password"
echo       - Enable "Email link (passwordless sign-in)"
echo       - Click Save
echo.
echo    ✅ Phone
echo       - Click Phone
echo       - Enable Phone authentication
echo       - Click Save
echo.
echo    ✅ Google
echo       - Click Google
echo       - Enable Google sign-in
echo       - Add your support email
echo       - Click Save
echo.
echo 5. Under Settings ^> Authorized domains, add:
echo    - localhost
echo    - setup-x-shell-flutter.firebaseapp.com
echo    - setup-x-shell-flutter.web.app
echo.
echo 6. For Google Sign-In, download google-services.json
echo    and GoogleService-Info.plist for mobile apps
echo.
echo Press any key to open Firebase Console...
pause
start https://console.firebase.google.com/project/setup-x-shell-flutter/authentication/providers