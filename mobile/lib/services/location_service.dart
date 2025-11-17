import 'package:location/location.dart' as loc;
import 'api_service.dart';
import 'dart:math';

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  final loc.Location _location = loc.Location();
  loc.LocationData? _currentLocation;

  // Request location permissions
  Future<bool> requestPermission() async {
    bool serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await _location.requestService();
      if (!serviceEnabled) {
        return false;
      }
    }

    loc.PermissionStatus permissionGranted = await _location.hasPermission();
    if (permissionGranted == loc.PermissionStatus.denied) {
      permissionGranted = await _location.requestPermission();
      if (permissionGranted != loc.PermissionStatus.granted) {
        return false;
      }
    }

    return true;
  }

  // Get current location
  Future<Map<String, double>?> getCurrentLocation() async {
    try {
      final hasPermission = await requestPermission();
      if (!hasPermission) {
        return null;
      }

      _currentLocation = await _location.getLocation();
      
      if (_currentLocation != null) {
        return {
          'latitude': _currentLocation!.latitude ?? 0.0,
          'longitude': _currentLocation!.longitude ?? 0.0,
        };
      }
      return null;
    } catch (e) {
      print('Error getting location: $e');
      return null;
    }
  }

  // Update user location on backend
  Future<bool> updateUserLocation({
    required double latitude,
    required double longitude,
    String? address,
  }) async {
    try {
      final response = await ApiService.post(
        '/users/location',
        {
          'coordinates': [longitude, latitude],
          'address': address,
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating location: $e');
      return false;
    }
  }

  // Calculate distance between two coordinates (Haversine formula)
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double R = 6371; // Earth radius in kilometers
    final double dLat = _toRadians(lat2 - lat1);
    final double dLon = _toRadians(lon2 - lon1);

    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    final double distance = R * c;

    return distance;
  }

  static double _toRadians(double degrees) {
    return degrees * (pi / 180);
  }

  // Get location stream for real-time updates
  Stream<loc.LocationData>? getLocationStream() {
    return _location.onLocationChanged;
  }
}

