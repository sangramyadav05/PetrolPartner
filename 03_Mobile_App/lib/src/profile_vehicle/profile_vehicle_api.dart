import '../auth/api_client.dart';
import 'models.dart';

class ProfileVehicleApi {
  const ProfileVehicleApi(this.client);

  final ApiClient client;

  Future<Profile> getProfile() async {
    final response = await client.get('/profile') as Map<String, dynamic>;
    return Profile.fromJson(response);
  }

  Future<Profile> updateProfile({required String profileImage}) async {
    final response =
        await client.patch('/profile', {'profileImage': profileImage})
            as Map<String, dynamic>;
    return Profile.fromJson(response);
  }

  Future<List<Vehicle>> getVehicles() async {
    final response = await client.get('/vehicles') as List<dynamic>;
    return response
        .map((item) => Vehicle.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Vehicle> getVehicle(String id) async {
    final response = await client.get('/vehicles/$id') as Map<String, dynamic>;
    return Vehicle.fromJson(response);
  }

  Future<Vehicle> createVehicle({
    required VehicleType vehicleType,
    required String make,
    required String model,
    required String registrationNumber,
    required double mileage,
  }) async {
    final response =
        await client.post('/vehicles', {
              'vehicleType': vehicleType.apiValue,
              'make': make,
              'model': model,
              'registrationNumber': registrationNumber,
              'mileage': mileage,
            })
            as Map<String, dynamic>;
    return Vehicle.fromJson(response);
  }

  Future<Vehicle> updateVehicle(
    String id, {
    VehicleType? vehicleType,
    String? make,
    String? model,
    double? mileage,
    bool? isActive,
  }) async {
    final body = <String, dynamic>{};
    if (vehicleType != null) body['vehicleType'] = vehicleType.apiValue;
    if (make != null) body['make'] = make;
    if (model != null) body['model'] = model;
    if (mileage != null) body['mileage'] = mileage;
    if (isActive != null) body['isActive'] = isActive;
    final response =
        await client.patch('/vehicles/$id', body) as Map<String, dynamic>;
    return Vehicle.fromJson(response);
  }

  Future<Vehicle> deactivateVehicle(String id) async {
    final response =
        await client.delete('/vehicles/$id') as Map<String, dynamic>;
    return Vehicle.fromJson(response);
  }
}
