# Community Resources Mobile App

## Setup Instructions

1. Install Flutter SDK from https://flutter.dev
2. Run `flutter pub get` to install dependencies
3. Configure Google Maps API key in `android/app/src/main/AndroidManifest.xml` and `ios/Runner/AppDelegate.swift`
4. Update API base URL in `lib/services/api_service.dart`
5. Run `flutter run` to start the app

## Android Configuration

Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>

<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_GOOGLE_MAPS_API_KEY"/>
```

## iOS Configuration

Add to `ios/Runner/Info.plist`:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>We need your location to show nearby resources</string>
<key>NSCameraUsageDescription</key>
<string>We need camera access to upload resource images</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>We need photo library access to upload resource images</string>
```

