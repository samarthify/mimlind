# Community Resource Sharing Mobile App

A mobile application that connects donors and recipients in low-income communities for sharing essential resources (food, clothing, household items) with real-time GPS location tracking.

## Project Structure

```
├── backend/          # Node.js/Express REST API
│   ├── config/      # Database configuration
│   ├── models/       # MongoDB models (User, Resource, Location)
│   ├── routes/       # API routes (auth, users, resources)
│   ├── middleware/   # Authentication middleware
│   └── services/     # Location services
│
└── mobile/          # Flutter mobile app
    ├── lib/
    │   ├── models/      # Data models
    │   ├── services/    # API and location services
    │   ├── providers/   # State management
    │   ├── screens/     # UI screens
    │   ├── widgets/     # Reusable widgets
    │   └── theme/       # App theme
    └── android/         # Android configuration
    └── ios/             # iOS configuration
```

## Features

- **User Authentication**: Email/password registration and login with JWT tokens
- **Role-Based Access**: Separate interfaces for donors and recipients
- **Real-Time Location Tracking**: GPS-based location services with Google Maps integration
- **Resource Management**: Create, view, update, and delete resource listings
- **Category Filtering**: Filter resources by category (food, clothing, household)
- **Distance Calculation**: Show distance to resources from user location
- **Map & List Views**: Toggle between map and list views
- **Profile Management**: View and manage user profile and resource history

## Backend Setup

1. Navigate to the backend directory:
   ```bash
   cd backend
   ```

2. Install dependencies:
   ```bash
   npm install
   ```

3. Create a `.env` file (copy from `.env.example`):
   ```env
   PORT=5000
   MONGODB_URI=mongodb://localhost:27017/community-resources
   JWT_SECRET=your-super-secret-jwt-key-change-this-in-production
   JWT_EXPIRE=7d
   NODE_ENV=development
   ```

4. Start MongoDB (if running locally):
   ```bash
   mongod
   ```

5. Run the server:
   ```bash
   npm start
   # or for development with auto-reload
   npm run dev
   ```

The API will be available at `http://localhost:5000`

## Mobile App Setup

1. Install Flutter SDK from [flutter.dev](https://flutter.dev)

2. Navigate to the mobile directory:
   ```bash
   cd mobile
   ```

3. Install dependencies:
   ```bash
   flutter pub get
   ```

4. Configure Google Maps API:
   - Get a Google Maps API key from [Google Cloud Console](https://console.cloud.google.com/)
   - Update `android/app/src/main/AndroidManifest.xml` with your API key
   - Update `ios/Runner/AppDelegate.swift` with your API key (for iOS)

5. Update API base URL in `lib/services/api_service.dart`:
   ```dart
   static const String baseUrl = 'http://YOUR_IP_ADDRESS:5000/api';
   ```
   For Android emulator, use `http://10.0.2.2:5000/api`
   For iOS simulator, use `http://localhost:5000/api`
   For physical devices, use your computer's IP address

6. Run the app:
   ```bash
   flutter run
   ```

## API Endpoints

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login user
- `GET /api/auth/me` - Get current user (protected)

### Users
- `GET /api/users/profile` - Get user profile (protected)
- `PUT /api/users/profile` - Update user profile (protected)
- `POST /api/users/location` - Update user location (protected)

### Resources
- `GET /api/resources` - List resources (with optional filters)
- `GET /api/resources/:id` - Get resource details
- `POST /api/resources` - Create resource (protected, donors only)
- `PUT /api/resources/:id` - Update resource (protected, owner only)
- `DELETE /api/resources/:id` - Delete resource (protected, owner only)
- `PUT /api/resources/:id/claim` - Claim resource (protected, recipients only)
- `GET /api/resources/my/listings` - Get user's listings (protected)
- `GET /api/resources/my/claimed` - Get user's claimed resources (protected)

## Technologies Used

### Backend
- Node.js
- Express.js
- MongoDB with Mongoose
- JWT for authentication
- bcryptjs for password hashing

### Frontend
- Flutter
- Provider for state management
- Google Maps Flutter
- Location services
- HTTP for API communication

## License

ISC

