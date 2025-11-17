class LocationModel {
  final String? id;
  final String userId;
  final Coordinates coordinates;
  final String? address;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  LocationModel({
    this.id,
    required this.userId,
    required this.coordinates,
    this.address,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: json['_id'] ?? json['id'],
      userId: json['userId'] ?? '',
      coordinates: Coordinates.fromJson(json['coordinates'] ?? {}),
      address: json['address'],
      isActive: json['isActive'] ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'coordinates': [coordinates.longitude, coordinates.latitude],
      'address': address,
    };
  }
}

class Coordinates {
  final String type;
  final List<double> coordinates; // [longitude, latitude]

  Coordinates({
    this.type = 'Point',
    required this.coordinates,
  });

  factory Coordinates.fromJson(Map<String, dynamic> json) {
    return Coordinates(
      type: json['type'] ?? 'Point',
      coordinates: List<double>.from(
        json['coordinates']?.map((x) => x.toDouble()) ?? [],
      ),
    );
  }

  double get latitude => coordinates.isNotEmpty ? coordinates[1] : 0.0;
  double get longitude => coordinates.isNotEmpty ? coordinates[0] : 0.0;
}

