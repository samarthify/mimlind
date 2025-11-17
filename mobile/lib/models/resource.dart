class Resource {
  final String? id;
  final String title;
  final String description;
  final String category; // 'food', 'clothing', 'household'
  final List<String> images;
  final String donorId;
  final UserInfo? donor;
  final String status; // 'available', 'claimed', 'completed'
  final String? claimedById;
  final UserInfo? claimedBy;
  final Location? location;
  final String? quantity;
  final DateTime? expiryDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final double? distance; // Distance in km (calculated on client side)

  Resource({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    this.images = const [],
    required this.donorId,
    this.donor,
    this.status = 'available',
    this.claimedById,
    this.claimedBy,
    this.location,
    this.quantity,
    this.expiryDate,
    this.createdAt,
    this.updatedAt,
    this.distance,
  });

  factory Resource.fromJson(Map<String, dynamic> json) {
    return Resource(
      id: json['_id'] ?? json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      images: List<String>.from(json['images'] ?? []),
      donorId: json['donorId']?['_id'] ?? json['donorId'] ?? '',
      donor: json['donorId'] != null && json['donorId'] is Map
          ? UserInfo.fromJson(json['donorId'])
          : null,
      status: json['status'] ?? 'available',
      claimedById: json['claimedBy']?['_id'] ?? json['claimedBy'],
      claimedBy: json['claimedBy'] != null && json['claimedBy'] is Map
          ? UserInfo.fromJson(json['claimedBy'])
          : null,
      location: json['location'] != null
          ? Location.fromJson(json['location'])
          : null,
      quantity: json['quantity'],
      expiryDate: json['expiryDate'] != null
          ? DateTime.parse(json['expiryDate'])
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
      distance: json['distance']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'images': images,
      'coordinates': location?.coordinates ?? [],
      'address': location?.address,
      'quantity': quantity,
      'expiryDate': expiryDate?.toIso8601String(),
    };
  }
}

class UserInfo {
  final String? id;
  final String? name;
  final String? email;
  final String? phone;

  UserInfo({
    this.id,
    this.name,
    this.email,
    this.phone,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: json['_id'] ?? json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
    );
  }
}

class Location {
  final String type;
  final List<double> coordinates; // [longitude, latitude]
  final String? address;

  Location({
    this.type = 'Point',
    required this.coordinates,
    this.address,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      type: json['type'] ?? 'Point',
      coordinates: List<double>.from(
        json['coordinates']?.map((x) => x.toDouble()) ?? [],
      ),
      address: json['address'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'coordinates': coordinates,
      'address': address,
    };
  }

  double get latitude => coordinates.isNotEmpty ? coordinates[1] : 0.0;
  double get longitude => coordinates.isNotEmpty ? coordinates[0] : 0.0;
}

