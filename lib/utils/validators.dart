String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Enter your email.';
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  if (!ok) return 'Enter a valid email address.';
  return null;
}

String? validatePassword(String? value) {
  final password = value ?? '';
  if (password.isEmpty) return 'Enter a password.';
  if (password.length < 6) return 'Use at least 6 characters.';
  return null;
}

String? validateConfirm(String? value, String password) {
  if ((value ?? '').isEmpty) return 'Confirm your password.';
  if (value != password) return 'Passwords do not match.';
  return null;
}

String? validateRequired(String? value, String message) {
  if ((value ?? '').trim().isEmpty) return message;
  return null;
}
