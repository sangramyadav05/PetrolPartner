class Profile {
  const Profile({
    required this.id,
    required this.userId,
    required this.name,
    required this.phone,
    required this.email,
    required this.phoneVerified,
    required this.emailVerified,
    required this.accountStatus,
    required this.role,
    required this.profileImage,
    required this.rating,
    required this.completedRides,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      userId: json['userId'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String,
      phoneVerified: json['phoneVerified'] as bool? ?? false,
      emailVerified: json['emailVerified'] as bool? ?? false,
      accountStatus: json['accountStatus'] as String? ?? 'ACTIVE',
      role: json['role'] as String? ?? 'USER',
      profileImage: json['profileImage'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      completedRides: (json['completedRides'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String userId;
  final String name;
  final String phone;
  final String email;
  final bool phoneVerified;
  final bool emailVerified;
  final String accountStatus;
  final String role;
  final String? profileImage;
  final double rating;
  final int completedRides;
}

enum VehicleType { car, bike }

extension VehicleTypeValue on VehicleType {
  String get apiValue => this == VehicleType.car ? 'CAR' : 'BIKE';

  String get label => this == VehicleType.car ? 'Car' : 'Bike';
}

VehicleType vehicleTypeFromApi(String value) {
  return value == 'BIKE' ? VehicleType.bike : VehicleType.car;
}

class Vehicle {
  const Vehicle({
    required this.id,
    required this.userId,
    required this.vehicleType,
    required this.make,
    required this.model,
    required this.registrationNumber,
    required this.mileage,
    required this.verificationStatus,
    required this.isActive,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] as String,
      userId: json['userId'] as String,
      vehicleType: vehicleTypeFromApi(json['vehicleType'] as String),
      make: json['make'] as String,
      model: json['model'] as String,
      registrationNumber: json['registrationNumber'] as String,
      mileage: (json['mileage'] as num).toDouble(),
      verificationStatus: json['verificationStatus'] as String,
      isActive: json['isActive'] as bool,
    );
  }

  final String id;
  final String userId;
  final VehicleType vehicleType;
  final String make;
  final String model;
  final String registrationNumber;
  final double mileage;
  final String verificationStatus;
  final bool isActive;
}
