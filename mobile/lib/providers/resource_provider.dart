import 'package:flutter/foundation.dart';
import '../models/resource.dart';
import '../services/resource_service.dart';

class ResourceProvider with ChangeNotifier {
  List<Resource> _resources = [];
  List<Resource> _myListings = [];
  List<Resource> _myClaimed = [];
  bool _isLoading = false;
  String? _error;
  String? _selectedCategory;
  double? _userLatitude;
  double? _userLongitude;

  List<Resource> get resources => _resources;
  List<Resource> get myListings => _myListings;
  List<Resource> get myClaimed => _myClaimed;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get selectedCategory => _selectedCategory;

  void setUserLocation(double latitude, double longitude) {
    _userLatitude = latitude;
    _userLongitude = longitude;
  }

  void setSelectedCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> fetchResources({
    String? category,
    double? latitude,
    double? longitude,
    double? radius,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final fetchedResources = await ResourceService.getResources(
        category: category ?? _selectedCategory,
        latitude: latitude ?? _userLatitude,
        longitude: longitude ?? _userLongitude,
        radius: radius ?? 10.0,
        status: 'available',
      );
      _resources = fetchedResources;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createResource({
    required String title,
    required String description,
    required String category,
    required List<double> coordinates,
    List<String>? images,
    String? address,
    String? quantity,
    DateTime? expiryDate,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await ResourceService.createResource(
        title: title,
        description: description,
        category: category,
        coordinates: coordinates,
        images: images,
        address: address,
        quantity: quantity,
        expiryDate: expiryDate,
      );

      if (result['success']) {
        await fetchResources();
        await fetchMyListings();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = result['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> claimResource(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await ResourceService.claimResource(id);
      if (result['success']) {
        await fetchResources();
        await fetchMyClaimed();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = result['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchMyListings() async {
    try {
      _myListings = await ResourceService.getMyListings();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> fetchMyClaimed() async {
    try {
      _myClaimed = await ResourceService.getMyClaimed();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<bool> deleteResource(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await ResourceService.deleteResource(id);
      if (success) {
        await fetchResources();
        await fetchMyListings();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = 'Failed to delete resource';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

