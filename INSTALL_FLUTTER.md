# Installing Flutter on Windows

## Quick Installation Steps

### 1. Download Flutter SDK

1. Go to: https://docs.flutter.dev/get-started/install/windows
2. Download the Flutter SDK zip file
3. Extract it to a location like: `C:\src\flutter`
   - **Important:** Don't extract to `C:\Program Files\` (permissions issues)

### 2. Add Flutter to PATH

**Option A: Using System Environment Variables (Recommended)**

1. Press `Win + X` and select "System"
2. Click "Advanced system settings"
3. Click "Environment Variables"
4. Under "User variables", find "Path" and click "Edit"
5. Click "New" and add: `C:\src\flutter\bin` (or wherever you extracted Flutter)
6. Click OK on all dialogs
7. **Close and reopen your terminal/PowerShell**

**Option B: Using PowerShell (Current Session Only)**

```powershell
$env:PATH += ";C:\src\flutter\bin"
```

### 3. Verify Installation

Open a **NEW** PowerShell window and run:

```powershell
flutter doctor
```

This will check your setup and show what's missing.

### 4. Install Additional Requirements

Flutter doctor will tell you what to install:

- **Android Studio** (for Android development)
  - Download: https://developer.android.com/studio
  - During installation, make sure to install Android SDK and Android SDK Platform

- **Android License Acceptance:**
  ```powershell
  flutter doctor --android-licenses
  ```

### 5. Verify Everything Works

```powershell
flutter doctor -v
```

You should see checkmarks (✓) for:
- Flutter
- Android toolchain (if developing for Android)
- VS Code or Android Studio

---

## Alternative: Use Android Studio to Run Flutter

If you have Android Studio installed:

1. Open Android Studio
2. Install Flutter plugin:
   - File > Settings > Plugins
   - Search "Flutter"
   - Install (Dart plugin will install automatically)
3. Open the project:
   - File > Open > Select `mobile` folder
4. Run the app from Android Studio

---

## Quick Test After Installation

```powershell
cd mobile
flutter pub get
flutter run
```

---

## Troubleshooting

**"flutter: command not found"**
- Make sure you added Flutter to PATH
- Close and reopen terminal
- Verify path: `C:\src\flutter\bin\flutter.bat` exists

**"Android licenses not accepted"**
```powershell
flutter doctor --android-licenses
# Press 'y' for each license
```

**"No devices found"**
- Start an Android emulator from Android Studio
- Or connect a physical device via USB with USB debugging enabled

---

## For Now: Test Backend Only

While installing Flutter, you can test the backend:

1. Start MongoDB
2. Start backend server: `cd backend && npm start`
3. Test API endpoints using:
   - Browser: `http://localhost:5000/api/health`
   - Postman
   - curl commands

The mobile app can be set up later once Flutter is installed.

