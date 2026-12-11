class AuthValidators {
  const AuthValidators._();

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Email is required';
    if (value.length > 100) return 'Max 100 characters';
    if (!_email.hasMatch(value)) return 'Enter a valid email';
    return null;
  }

  static String? loginPassword(String? v) =>
      (v == null || v.isEmpty) ? 'Password is required' : null;

  /// Mirrors Django's default validators (min length 8, not entirely numeric).
  static String? newPassword(String? v) {
    final value = v ?? '';
    if (value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'At least 8 characters';
    if (RegExp(r'^\d+$').hasMatch(value)) return 'Password cannot be entirely numeric';
    return null;
  }

  static String? name(String? v, {int max = 100, String label = 'Name'}) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return '$label is required';
    if (value.length > max) return 'Max $max characters';
    return null;
  }
}
