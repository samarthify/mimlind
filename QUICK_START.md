# Quick Start Guide

## Prerequisites

### For Backend:
- Node.js (v14 or higher) - [Download](https://nodejs.org/)
- MongoDB (local or cloud) - [Download](https://www.mongodb.com/try/download/community) or use [MongoDB Atlas](https://www.mongodb.com/cloud/atlas) (free cloud option)

### For Mobile App:
- Flutter SDK (v3.0 or higher) - [Install Flutter](https://flutter.dev/docs/get-started/install)
- Android Studio (for Android) or Xcode (for iOS)
- Google Maps API Key - [Get API Key](https://console.cloud.google.com/)

---

## Step 1: Setup Backend

### 1.1 Install Backend Dependencies

Open a terminal in the project root and run:

```bash
cd backend
npm install
```

### 1.2 Create Environment File

Create a `.env` file in the `backend` directory:

**Windows (PowerShell):**
```powershell
cd backend
Copy-Item .env.example .env
```

**Or manually create `backend/.env` with:**
```env
PORT=5000
MONGODB_URI=mongodb://localhost:27017/community-resources
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production
JWT_EXPIRE=7d
NODE_ENV=development
```

**For MongoDB Atlas (Cloud):**
```env
PORT=5000
MONGODB_URI=mongodb+srv://username:password@cluster.mongodb.net/community-resources?retryWrites=true&w=majority
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production
JWT_EXPIRE=7d
NODE_ENV=development
```

### 1.3 Start MongoDB

**Option A: Local MongoDB**
```bash
# Windows (if MongoDB is installed as a service, it may already be running)
# Check if running: Open Services and look for MongoDB

# Or start manually:
mongod
```

**Option B: MongoDB Atlas (Cloud) - Recommended for beginners**
1. Go to [MongoDB Atlas](https://www.mongodb.com/cloud/atlas)
2. Create a free account
3. Create a cluster (free tier available)
4. Get your connection string
5. Update `MONGODB_URI` in `.env` file

### 1.4 Run Backend Server

```bash
# Make sure you're in the backend directory
cd backend

# Start the server
npm start

# OR for development with auto-reload (if nodemon is installed)
npm run dev
```

You should see:
```
Server running in development mode on port 5000
MongoDB Connected: ...
```

**Test the backend:**
Open browser and go to: `http://localhost:5000/api/health`
You should see: `{"status":"OK","message":"Server is running"}`

---

## Step 2: Setup Mobile App

### 2.1 Check Flutter Installation

```bash
flutter doctor
```

Fix any issues shown by `flutter doctor`.

### 2.2 Install Flutter Dependencies

```bash
cd mobile
flutter pub get
```

### 2.3 Get Google Maps API Key

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select existing
3. Enable "Maps SDK for Android" and "Maps SDK for iOS"
4. Create credentials (API Key)
5. Copy your API key

### 2.4 Configure Google Maps API Key

**For Android:**
Edit `mobile/android/app/src/main/AndroidManifest.xml` and replace:
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_GOOGLE_MAPS_API_KEY"/>
```

**For iOS:**
Edit `mobile/ios/Runner/AppDelegate.swift` and add:
```swift
GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY")
```

### 2.5 Update API Base URL

Edit `mobile/lib/services/api_service.dart` and update the base URL:

**For Android Emulator:**
```dart
static const String baseUrl = 'http://10.0.2.2:5000/api';
```

**For iOS Simulator:**
```dart
static const String baseUrl = 'http://localhost:5000/api';
```

**For Physical Device:**
1. Find your computer's IP address:
   - Windows: `ipconfig` (look for IPv4 Address)
   - Mac/Linux: `ifconfig` or `ip addr`
2. Update the URL:
```dart
static const String baseUrl = 'http://YOUR_IP_ADDRESS:5000/api';
// Example: 'http://192.168.1.100:5000/api'
```

**Important:** Make sure your phone and computer are on the same WiFi network!

### 2.6 Run the Mobile App

**For Android:**
```bash
cd mobile
flutter run
```

**For iOS (Mac only):**
```bash
cd mobile
flutter run
```

**Or run on a specific device:**
```bash
flutter devices  # List available devices
flutter run -d <device-id>
```

---

## Step 3: Test the Application

### 3.1 Create a Test User

1. Open the app
2. Tap "Don't have an account? Register"
3. Fill in:
   - Email: `test@example.com`
   - Password: `password123`
   - Select role: **Donor** or **Recipient**
4. Tap "Register"

### 3.2 Test Features

**As a Donor:**
- Tap the "+" button to create a resource
- Fill in the form and submit
- View your listings in Profile tab

**As a Recipient:**
- Browse resources on the home screen
- Filter by category (Food, Clothing, Household)
- Tap a resource to view details
- Tap "Claim Resource" to claim it

---

## Troubleshooting

### Backend Issues

**MongoDB Connection Error:**
- Make sure MongoDB is running: `mongod` or check Windows Services
- Verify `MONGODB_URI` in `.env` is correct
- For Atlas: Check your IP is whitelisted in Atlas dashboard

**Port Already in Use:**
- Change `PORT` in `.env` to a different port (e.g., 5001)
- Or stop the process using port 5000

**Module Not Found:**
```bash
cd backend
rm -rf node_modules
npm install
```

### Mobile App Issues

**Google Maps Not Showing:**
- Verify API key is correctly set in AndroidManifest.xml
- Make sure Maps SDK is enabled in Google Cloud Console
- Check API key restrictions in Google Cloud Console

**Cannot Connect to Backend:**
- Verify backend is running: `http://localhost:5000/api/health`
- Check API base URL in `api_service.dart`
- For physical device: Ensure same WiFi network
- Check Windows Firewall isn't blocking port 5000

**Location Permission Denied:**
- Go to device Settings > Apps > Community Resources > Permissions
- Enable Location permission

**Flutter Build Errors:**
```bash
cd mobile
flutter clean
flutter pub get
flutter run
```

### Common Commands

**Backend:**
```bash
cd backend
npm start          # Start server
npm run dev        # Start with auto-reload (if nodemon installed)
```

**Mobile:**
```bash
cd mobile
flutter pub get    # Install dependencies
flutter clean      # Clean build
flutter run        # Run app
flutter doctor     # Check setup
```

---

## Development Tips

1. **Keep backend running** in one terminal
2. **Hot reload** works in Flutter - save files to see changes instantly
3. **Check console logs** for errors
4. **Use Postman** or similar to test API endpoints directly
5. **MongoDB Compass** is great for viewing database data

---

## Next Steps

- Customize the theme in `mobile/lib/theme/app_theme.dart`
- Add image upload functionality for resources
- Implement push notifications
- Add messaging between users
- Deploy backend to Heroku/Railway/DigitalOcean
- Deploy mobile app to Google Play/App Store

