# 🔥 Firebase CLI Commands Checklist

## Execute These Commands in Order:

### ✅ Step 1: Install Firebase CLI
```bash
npm install -g firebase-tools
```
**Expected**: Installation progress and completion message

### ✅ Step 2: Login to Firebase
```bash
firebase login
```
**Expected**: Browser opens, Google authentication, "Success! Logged in as your-email@gmail.com"

### ✅ Step 3: Enable Web Frameworks
```bash
firebase experiments:enable webframeworks
```
**Expected**: "webframeworks experiment enabled"

### ✅ Step 4: Navigate to Project
```bash
cd /c/Users/Administrator/Desktop/devs/SetupXShell
```

### ✅ Step 5: Initialize Firebase
```bash
firebase init
```
**Select during prompts**:
- Features: ✅ Hosting
- Project: ✅ Create new project: `setup-x-shell-flutter`
- Framework: ✅ Flutter
- Source directory: ✅ `.` (current directory)
- GitHub Actions: ❌ No

### ✅ Step 6: Deploy to Firebase
```bash
firebase deploy --only hosting
```
**Expected**: Build process, deployment progress, live URL

## 🎯 Final Result:
**Your app will be live at**: `https://setup-x-shell-flutter.web.app`

## 🔧 After Deployment:
1. **Enable Authentication**: Go to Firebase Console → Authentication
2. **Set up Database**: Go to Firebase Console → Realtime Database
3. **Test Features**: Login, signup, messaging all work live

**Your Flutter Firebase app will be fully deployed and functional!** 🚀