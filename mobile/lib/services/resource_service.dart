import 'dart:convert';
import '../models/resource.dart';
import 'api_service.dart';

class ResourceService {
  static Future<List<Resource>> getResources({
    String? category,
    double? latitude,
    double? longitude,
    double? radius,
    String? status,
  }) async {
    try {
      String queryParams = '';
      if (category != null) queryParams += 'category=$category&';
      if (latitude != null) queryParams += 'latitude=$latitude&';
      if (longitude != null) queryParams += 'longitude=$longitude&';
      if (radius != null) queryParams += 'radius=$radius&';
      if (status != null) queryParams += 'status=$status&';
      
      if (queryParams.isNotEmpty) {
        queryParams = '?${queryParams.substring(0, queryParams.length - 1)}';
      }

      final response = await ApiService.get('/resources$queryParams', includeAuth: false);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Resource.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Error fetching resources: $e');
      return [];
    }
  }

  static Future<Resource?> getResourceById(String id) async {
    try {
      final response = await ApiService.get('/resources/$id', includeAuth: false);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Resource.fromJson(data);
      } else {
        return null;
      }
    } catch (e) {
      print('Error fetching resource: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>> createResource({
    required String title,
    required String description,
    required String category,
    required List<double> coordinates,
    List<String>? images,
    String? address,
    String? quantity,
    DateTime? expiryDate,
  }) async {
    try {
      final response = await ApiService.post(
        '/resources',
        {
          'title': title,
          'description': description,
          'category': category,
          'coordinates': coordinates,
          'images': images ?? [],
          'address': address,
          'quantity': quantity,
          'expiryDate': expiryDate?.toIso8601String(),
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {
          'success': true,
          'resource': Resource.fromJson(data),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to create resource',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  static Future<Map<String, dynamic>> updateResource({
    required String id,
    String? title,
    String? description,
    String? category,
    List<String>? images,
    String? quantity,
    DateTime? expiryDate,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (title != null) body['title'] = title;
      if (description != null) body['description'] = description;
      if (category != null) body['category'] = category;
      if (images != null) body['images'] = images;
      if (quantity != null) body['quantity'] = quantity;
      if (expiryDate != null) body['expiryDate'] = expiryDate.toIso8601String();

      final response = await ApiService.put('/resources/$id', body);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'resource': Resource.fromJson(data),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to update resource',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  static Future<bool> deleteResource(String id) async {
    try {
      final response = await ApiService.delete('/resources/$id');
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting resource: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>> claimResource(String id) async {
    try {
      final response = await ApiService.put('/resources/$id/claim', {});

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'resource': Resource.fromJson(data),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to claim resource',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  static Future<List<Resource>> getMyListings() async {
    try {
      final response = await ApiService.get('/resources/my/listings');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Resource.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Error fetching my listings: $e');
      return [];
    }
  }

  static Future<List<Resource>> getMyClaimed() async {
    try {
      final response = await ApiService.get('/resources/my/claimed');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Resource.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Error fetching claimed resources: $e');
      return [];
    }
  }
}

