class User {
  final String? id;
  final String email;
  final String role; // 'donor' or 'recipient'
  final String? name;
  final String? phone;
  final Location? location;

  User({
    this.id,
    required this.email,
    required this.role,
    this.name,
    this.phone,
    this.location,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? json['id'],
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      name: json['name'],
      phone: json['phone'],
      location: json['location'] != null
          ? Location.fromJson(json['location'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'role': role,
      'name': name,
      'phone': phone,
      'location': location?.toJson(),
    };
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

