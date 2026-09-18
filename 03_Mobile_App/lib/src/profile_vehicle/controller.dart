import 'package:flutter/foundation.dart';

import '../auth/models.dart';
import 'models.dart';
import 'profile_vehicle_api.dart';

class ProfileVehicleController extends ChangeNotifier {
  ProfileVehicleController(this.api);

  final ProfileVehicleApi api;
  Profile? profile;
  List<Vehicle> vehicles = [];
  String? error;
  bool isLoading = false;

  Future<bool> loadProfile() async {
    return _run(() async {
      profile = await api.getProfile();
      return true;
    });
  }

  Future<bool> updateProfile(String profileImage) async {
    return _run(() async {
      profile = await api.updateProfile(profileImage: profileImage);
      return true;
    });
  }

  Future<bool> loadVehicles() async {
    return _run(() async {
      vehicles = await api.getVehicles();
      return true;
    });
  }

  Future<Vehicle?> loadVehicle(String id) async {
    Vehicle? result;
    await _run(() async {
      result = await api.getVehicle(id);
      return true;
    });
    return result;
  }

  Future<Vehicle?> createVehicle({
    required VehicleType vehicleType,
    required String make,
    required String model,
    required String registrationNumber,
    required double mileage,
  }) async {
    Vehicle? result;
    final ok = await _run(() async {
      result = await api.createVehicle(
        vehicleType: vehicleType,
        make: make,
        model: model,
        registrationNumber: registrationNumber,
        mileage: mileage,
      );
      vehicles = [...vehicles, result!];
      return true;
    });
    return ok ? result : null;
  }

  Future<Vehicle?> updateVehicle(
    String id, {
    VehicleType? vehicleType,
    String? make,
    String? model,
    double? mileage,
    bool? isActive,
  }) async {
    Vehicle? result;
    final ok = await _run(() async {
      result = await api.updateVehicle(
        id,
        vehicleType: vehicleType,
        make: make,
        model: model,
        mileage: mileage,
        isActive: isActive,
      );
      _replaceVehicle(result!);
      return true;
    });
    return ok ? result : null;
  }

  Future<Vehicle?> deactivateVehicle(String id) {
    return updateVehicle(id, isActive: false);
  }

  Future<bool> _run(Future<bool> Function() action) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      return await action();
    } on ApiException catch (exception) {
      error = exception.message;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void _replaceVehicle(Vehicle vehicle) {
    vehicles = [
      for (final current in vehicles)
        if (current.id == vehicle.id) vehicle else current,
    ];
  }
}
