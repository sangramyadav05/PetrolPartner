import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:petrolpartner_mobile/src/auth/api_client.dart';
import 'package:petrolpartner_mobile/src/profile_vehicle/models.dart';
import 'package:petrolpartner_mobile/src/profile_vehicle/profile_vehicle_api.dart';
import 'package:petrolpartner_mobile/src/profile_vehicle/validation.dart';

class FakeHttpClient extends http.BaseClient {
  FakeHttpClient(this.responses);

  final List<http.StreamedResponse> responses;
  final requests = <http.BaseRequest>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    return responses.removeAt(0);
  }
}

http.StreamedResponse jsonResponse(Object body, [int status = 200]) {
  return http.StreamedResponse(
    Stream.value(utf8.encode(jsonEncode(body))),
    status,
  );
}

Map<String, dynamic> vehicleJson({bool active = true}) => {
  'id': 'vehicle-1',
  'userId': 'user-1',
  'vehicleType': 'CAR',
  'make': 'Toyota',
  'model': 'Corolla',
  'registrationNumber': 'MH12AB1234',
  'mileage': 18.5,
  'verificationStatus': 'PENDING',
  'isActive': active,
};

void main() {
  test('parses profile and vehicle models', () {
    final profile = Profile.fromJson({
      'id': 'profile-1',
      'userId': 'user-1',
      'name': 'Aarav',
      'phone': '+919876543210',
      'email': 'aarav@example.com',
      'phoneVerified': true,
      'emailVerified': true,
      'accountStatus': 'ACTIVE',
      'role': 'USER',
      'profileImage': 'profile.jpg',
      'rating': 4.5,
      'completedRides': 3,
    });
    final vehicle = Vehicle.fromJson(vehicleJson());

    expect(profile.rating, 4.5);
    expect(profile.completedRides, 3);
    expect(vehicle.vehicleType, VehicleType.car);
    expect(vehicle.mileage, 18.5);
  });

  test('validates profile and vehicle fields', () {
    expect(validateProfileImage('reference.jpg'), isNull);
    expect(validateProfileImage(''), isNotNull);
    expect(validateVehicleText('Toyota', 'Make'), isNull);
    expect(validateVehicleText('', 'Make'), isNotNull);
    expect(validateRegistration('MH12AB1234'), isNull);
    expect(validateRegistration('x'), isNotNull);
    expect(validateMileage('18.5'), isNull);
    expect(validateMileage('0'), isNotNull);
  });

  test('loads and updates profile through the existing API client', () async {
    final httpClient = FakeHttpClient([
      jsonResponse({
        'id': 'profile-1',
        'userId': 'user-1',
        'name': 'Aarav',
        'phone': '+919876543210',
        'email': 'aarav@example.com',
        'profileImage': null,
        'rating': 0,
        'completedRides': 0,
      }),
      jsonResponse({
        'id': 'profile-1',
        'userId': 'user-1',
        'name': 'Aarav',
        'phone': '+919876543210',
        'email': 'aarav@example.com',
        'profileImage': 'new-reference.jpg',
        'rating': 0,
        'completedRides': 0,
      }),
    ]);
    final api = ProfileVehicleApi(ApiClient(client: httpClient));

    final profile = await api.getProfile();
    final updated = await api.updateProfile(profileImage: 'new-reference.jpg');

    expect(profile.email, 'aarav@example.com');
    expect(updated.profileImage, 'new-reference.jpg');
    expect(httpClient.requests[1].method, 'PATCH');
    expect(httpClient.requests[1].url.path, '/api/v1/profile');
  });

  test('lists, creates, updates, and deactivates vehicles', () async {
    final httpClient = FakeHttpClient([
      jsonResponse([vehicleJson()]),
      jsonResponse(vehicleJson()),
      jsonResponse(vehicleJson()),
      jsonResponse(vehicleJson(active: false)),
    ]);
    final api = ProfileVehicleApi(ApiClient(client: httpClient));

    final listed = await api.getVehicles();
    final created = await api.createVehicle(
      vehicleType: VehicleType.car,
      make: 'Toyota',
      model: 'Corolla',
      registrationNumber: 'MH12AB1234',
      mileage: 18.5,
    );
    final updated = await api.updateVehicle('vehicle-1', mileage: 19.0);
    final deactivated = await api.deactivateVehicle('vehicle-1');

    expect(listed, hasLength(1));
    expect(created.id, 'vehicle-1');
    expect(updated.mileage, 18.5);
    expect(deactivated.isActive, false);
    expect(httpClient.requests.map((request) => request.method), [
      'GET',
      'POST',
      'PATCH',
      'DELETE',
    ]);
  });
}
