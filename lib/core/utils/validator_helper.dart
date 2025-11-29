class ValidatorHelper {
  /// Validate name (non-empty, min 3 chars)
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Name cannot be empty';
    if (value.trim().length < 3) return 'Name must be at least 3 characters';
    return null;
  }

  /// Validate email format
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email cannot be empty';
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) return 'Enter a valid email';
    return null;
  }

  /// Validate password (non-empty, min 6 chars)
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password cannot be empty';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  /// Validate phone number (digits only, min 10)
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) return 'Phone number cannot be empty';
    final phoneRegex = RegExp(r'^[0-9]{10,15}$');
    if (!phoneRegex.hasMatch(value)) return 'Enter a valid phone number';
    return null;
  }

  /// Confirm password match
  static String? validateConfirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return 'Confirm password cannot be empty';
    }
    if (value != password) return 'Passwords do not match';
    return null;
  }
}
