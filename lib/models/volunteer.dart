class Volunteer {
  final String id;
  final String name;
  final String phoneNumber;
  final String email;
  final double latitude;
  final double longitude;
  final String specialization;
  final bool isAvailable;
  final double distance; // Distance from user in km
  final DateTime lastSeen;
  final String profileImageUrl;

  Volunteer({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.email,
    required this.latitude,
    required this.longitude,
    required this.specialization,
    this.isAvailable = true,
    this.distance = 0.0,
    required this.lastSeen,
    this.profileImageUrl = '',
  });

  Volunteer copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    String? email,
    double? latitude,
    double? longitude,
    String? specialization,
    bool? isAvailable,
    double? distance,
    DateTime? lastSeen,
    String? profileImageUrl,
  }) {
    return Volunteer(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      specialization: specialization ?? this.specialization,
      isAvailable: isAvailable ?? this.isAvailable,
      distance: distance ?? this.distance,
      lastSeen: lastSeen ?? this.lastSeen,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'email': email,
      'latitude': latitude,
      'longitude': longitude,
      'specialization': specialization,
      'isAvailable': isAvailable,
      'distance': distance,
      'lastSeen': lastSeen.toIso8601String(),
      'profileImageUrl': profileImageUrl,
    };
  }

  factory Volunteer.fromJson(Map<String, dynamic> json) {
    return Volunteer(
      id: json['id'] as String,
      name: json['name'] as String,
      phoneNumber: json['phoneNumber'] as String,
      email: json['email'] as String,
      latitude: json['latitude'] as double,
      longitude: json['longitude'] as double,
      specialization: json['specialization'] as String,
      isAvailable: json['isAvailable'] as bool? ?? true,
      distance: json['distance'] as double? ?? 0.0,
      lastSeen: DateTime.parse(json['lastSeen'] as String),
      profileImageUrl: json['profileImageUrl'] as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Volunteer &&
        other.id == id &&
        other.name == name &&
        other.phoneNumber == phoneNumber &&
        other.email == email &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.specialization == specialization &&
        other.isAvailable == isAvailable &&
        other.distance == distance &&
        other.lastSeen == lastSeen &&
        other.profileImageUrl == profileImageUrl;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        phoneNumber.hashCode ^
        email.hashCode ^
        latitude.hashCode ^
        longitude.hashCode ^
        specialization.hashCode ^
        isAvailable.hashCode ^
        distance.hashCode ^
        lastSeen.hashCode ^
        profileImageUrl.hashCode;
  }

  @override
  String toString() {
    return 'Volunteer(id: $id, name: $name, phoneNumber: $phoneNumber, email: $email, latitude: $latitude, longitude: $longitude, specialization: $specialization, isAvailable: $isAvailable, distance: $distance, lastSeen: $lastSeen, profileImageUrl: $profileImageUrl)';
  }
}

class Hospital {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String phoneNumber;
  final String emergencyNumber;
  final List<String> specialties;
  final bool isEmergencyCenter;
  final double distance; // Distance from user in km

  Hospital({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.phoneNumber,
    required this.emergencyNumber,
    required this.specialties,
    this.isEmergencyCenter = false,
    this.distance = 0.0,
  });

  Hospital copyWith({
    String? id,
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    String? phoneNumber,
    String? emergencyNumber,
    List<String>? specialties,
    bool? isEmergencyCenter,
    double? distance,
  }) {
    return Hospital(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      emergencyNumber: emergencyNumber ?? this.emergencyNumber,
      specialties: specialties ?? this.specialties,
      isEmergencyCenter: isEmergencyCenter ?? this.isEmergencyCenter,
      distance: distance ?? this.distance,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'phoneNumber': phoneNumber,
      'emergencyNumber': emergencyNumber,
      'specialties': specialties,
      'isEmergencyCenter': isEmergencyCenter,
      'distance': distance,
    };
  }

  factory Hospital.fromJson(Map<String, dynamic> json) {
    return Hospital(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String,
      latitude: json['latitude'] as double,
      longitude: json['longitude'] as double,
      phoneNumber: json['phoneNumber'] as String,
      emergencyNumber: json['emergencyNumber'] as String,
      specialties: List<String>.from(json['specialties'] as List),
      isEmergencyCenter: json['isEmergencyCenter'] as bool? ?? false,
      distance: json['distance'] as double? ?? 0.0,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Hospital &&
        other.id == id &&
        other.name == name &&
        other.address == address &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.phoneNumber == phoneNumber &&
        other.emergencyNumber == emergencyNumber &&
        other.specialties == specialties &&
        other.isEmergencyCenter == isEmergencyCenter &&
        other.distance == distance;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        address.hashCode ^
        latitude.hashCode ^
        longitude.hashCode ^
        phoneNumber.hashCode ^
        emergencyNumber.hashCode ^
        specialties.hashCode ^
        isEmergencyCenter.hashCode ^
        distance.hashCode;
  }

  @override
  String toString() {
    return 'Hospital(id: $id, name: $name, address: $address, latitude: $latitude, longitude: $longitude, phoneNumber: $phoneNumber, emergencyNumber: $emergencyNumber, specialties: $specialties, isEmergencyCenter: $isEmergencyCenter, distance: $distance)';
  }
}

class Ambulance {
  final String id;
  final String name;
  final String phoneNumber;
  final double latitude;
  final double longitude;
  final bool isAvailable;
  final String driverName;
  final String vehicleNumber;
  final List<String> equipment;
  final double distance; // Distance from user in km

  Ambulance({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.latitude,
    required this.longitude,
    this.isAvailable = true,
    required this.driverName,
    required this.vehicleNumber,
    required this.equipment,
    this.distance = 0.0,
  });

  Ambulance copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    double? latitude,
    double? longitude,
    bool? isAvailable,
    String? driverName,
    String? vehicleNumber,
    List<String>? equipment,
    double? distance,
  }) {
    return Ambulance(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isAvailable: isAvailable ?? this.isAvailable,
      driverName: driverName ?? this.driverName,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      equipment: equipment ?? this.equipment,
      distance: distance ?? this.distance,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'latitude': latitude,
      'longitude': longitude,
      'isAvailable': isAvailable,
      'driverName': driverName,
      'vehicleNumber': vehicleNumber,
      'equipment': equipment,
      'distance': distance,
    };
  }

  factory Ambulance.fromJson(Map<String, dynamic> json) {
    return Ambulance(
      id: json['id'] as String,
      name: json['name'] as String,
      phoneNumber: json['phoneNumber'] as String,
      latitude: json['latitude'] as double,
      longitude: json['longitude'] as double,
      isAvailable: json['isAvailable'] as bool? ?? true,
      driverName: json['driverName'] as String,
      vehicleNumber: json['vehicleNumber'] as String,
      equipment: List<String>.from(json['equipment'] as List),
      distance: json['distance'] as double? ?? 0.0,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Ambulance &&
        other.id == id &&
        other.name == name &&
        other.phoneNumber == phoneNumber &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.isAvailable == isAvailable &&
        other.driverName == driverName &&
        other.vehicleNumber == vehicleNumber &&
        other.equipment == equipment &&
        other.distance == distance;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        phoneNumber.hashCode ^
        latitude.hashCode ^
        longitude.hashCode ^
        isAvailable.hashCode ^
        driverName.hashCode ^
        vehicleNumber.hashCode ^
        equipment.hashCode ^
        distance.hashCode;
  }

  @override
  String toString() {
    return 'Ambulance(id: $id, name: $name, phoneNumber: $phoneNumber, latitude: $latitude, longitude: $longitude, isAvailable: $isAvailable, driverName: $driverName, vehicleNumber: $vehicleNumber, equipment: $equipment, distance: $distance)';
  }
}
