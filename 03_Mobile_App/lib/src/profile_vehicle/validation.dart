String? validateProfileImage(String? value) {
  final image = value?.trim() ?? '';
  if (image.isEmpty) return 'Image reference is required';
  if (image.length > 500) return 'Image reference is too long';
  return null;
}

String? validateVehicleText(String? value, String label) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) {
    return '$label is required';
  }
  if (text.length > 80) {
    return '$label is too long';
  }
  return null;
}

String? validateRegistration(String? value) {
  final text = value?.trim() ?? '';
  if (text.length < 3 || text.length > 32) {
    return 'Enter a valid registration number';
  }
  return null;
}

String? validateMileage(String? value) {
  final mileage = double.tryParse(value?.trim() ?? '');
  if (mileage == null || mileage <= 0) {
    return 'Mileage must be greater than zero';
  }
  return null;
}
