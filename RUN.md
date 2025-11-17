# How to Run the Application

## Quick Start (Windows)

### 1. Start Backend Server

Open a terminal and run:

```powershell
# Navigate to backend
cd backend

# Install dependencies (first time only)
npm install

# Start the server
npm start
```

**Or double-click:** `backend/start.bat`

You should see: `Server running in development mode on port 5000`

### 2. Start Mobile App

Open a **NEW** terminal and run:

```powershell
# Navigate to mobile
cd mobile

# Install dependencies (first time only)
flutter pub get

# Run the app
flutter run
```

---

## Detailed Instructions

### Prerequisites Check

**Backend:**
- [ ] Node.js installed? Check: `node --version`
- [ ] MongoDB running? Check: `mongod` or use MongoDB Atlas (cloud)

**Mobile:**
- [ ] Flutter installed? Check: `flutter doctor`
- [ ] Android Studio or Xcode installed
- [ ] Google Maps API key obtained

### Step-by-Step

#### Backend Setup

1. **Create `.env` file** (already created in `backend/.env`):
   ```env
   PORT=5000
   MONGODB_URI=mongodb://localhost:27017/community-resources
   JWT_SECRET=your-super-secret-jwt-key-change-this-in-production
   JWT_EXPIRE=7d
   NODE_ENV=development
   ```

2. **Start MongoDB:**
   - **Option A (Local):** Run `mongod` in a terminal
   - **Option B (Cloud - Recommended):** Use [MongoDB Atlas](https://www.mongodb.com/cloud/atlas) and update `MONGODB_URI` in `.env`

3. **Install dependencies:**
   ```powershell
   cd backend
   npm install
   ```

4. **Start server:**
   ```powershell
   npm start
   ```

5. **Verify backend is running:**
   - Open browser: `http://localhost:5000/api/health`
   - Should see: `{"status":"OK","message":"Server is running"}`

#### Mobile App Setup

1. **Update API URL** in `mobile/lib/services/api_service.dart`:
   
   **For Android Emulator:**
   ```dart
   static const String baseUrl = 'http://10.0.2.2:5000/api';
   ```
   
   **For Physical Device:**
   ```dart
   static const String baseUrl = 'http://YOUR_COMPUTER_IP:5000/api';
   ```
   To find your IP: Run `ipconfig` and look for "IPv4 Address"

2. **Add Google Maps API Key:**
   - Edit `mobile/android/app/src/main/AndroidManifest.xml`
   - Replace `YOUR_GOOGLE_MAPS_API_KEY` with your actual API key

3. **Install dependencies:**
   ```powershell
   cd mobile
   flutter pub get
   ```

4. **Run the app:**
   ```powershell
   flutter run
   ```

---

## Testing

1. **Register a new user:**
   - Open app
   - Tap "Register"
   - Enter email, password, select role (Donor or Recipient)
   - Tap "Register"

2. **As a Donor:**
   - Tap the "+" button (bottom right)
   - Create a resource listing
   - View in Profile > My Listings

3. **As a Recipient:**
   - Browse resources on home screen
   - Filter by category
   - Tap a resource to view details
   - Tap "Claim Resource"

---

## Troubleshooting

### Backend won't start

**Error: "Cannot find module"**
```powershell
cd backend
rm -r node_modules
npm install
```

**Error: "MongoDB connection failed"**
- Check MongoDB is running: `mongod`
- Or use MongoDB Atlas (cloud) and update `.env` file
- Verify connection string is correct

**Error: "Port 5000 already in use"**
- Change `PORT=5001` in `.env` file
- Update mobile app API URL accordingly

### Mobile app won't connect

**"Network error" or "Connection refused"**
- Verify backend is running: `http://localhost:5000/api/health`
- Check API URL in `api_service.dart`
- For physical device: Ensure phone and computer on same WiFi
- Check Windows Firewall isn't blocking port 5000

**Maps not showing**
- Verify Google Maps API key is set correctly
- Check API key restrictions in Google Cloud Console
- Ensure Maps SDK is enabled

**Location permission denied**
- Go to device Settings > Apps > Community Resources > Permissions
- Enable Location permission

---

## Common Commands

```powershell
# Backend
cd backend
npm install          # Install dependencies
npm start            # Start server
npm run dev          # Start with auto-reload

# Mobile
cd mobile
flutter pub get      # Install dependencies
flutter clean        # Clean build
flutter run          # Run app
flutter doctor       # Check setup
```

---

## Need More Help?

See `QUICK_START.md` for detailed setup instructions.

