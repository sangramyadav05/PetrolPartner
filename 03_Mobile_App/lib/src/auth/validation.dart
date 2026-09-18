String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Email is required';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'Enter a valid email';
  }
  return null;
}

String? validatePhone(String? value) {
  final phone = value?.trim() ?? '';
  if (phone.isEmpty) return 'Phone is required';
  if (!RegExp(r'^\+?[1-9]\d{7,14}$').hasMatch(phone)) {
    return 'Enter a valid phone number';
  }
  return null;
}

String? validatePassword(String? value) {
  if ((value ?? '').length < 8) return 'Password must be at least 8 characters';
  return null;
}

String? validateRequired(String? value, String label) {
  if (value?.trim().isEmpty ?? true) return '$label is required';
  return null;
}

String? validateOtp(String? value) {
  if (!RegExp(r'^\d{6}$').hasMatch(value ?? '')) return 'Enter the 6-digit OTP';
  return null;
}
