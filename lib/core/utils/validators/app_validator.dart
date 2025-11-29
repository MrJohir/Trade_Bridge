import 'package:get/get.dart';

/// Comprehensive validator class for all app forms
/// Provides consistent validation across the entire application
class AppValidator {
  AppValidator._();

  /// Validate required fields
  static String? validateRequired(String? value, {String fieldName = 'Field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validate email format
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!GetUtils.isEmail(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  /// Validate phone number
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    // Remove any non-digit characters for validation
    final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.length < 10) {
      return 'Please enter a valid phone number';
    }
    if (digitsOnly.length > 15) {
      return 'Phone number is too long';
    }
    return null;
  }

  /// Validate full name
  static String? validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required';
    }
    if (value.trim().length < 2) {
      return 'Full name must be at least 2 characters';
    }
    if (value.trim().length > 50) {
      return 'Full name is too long';
    }
    // Check if it contains at least one letter
    if (!RegExp(r'[a-zA-Z]').hasMatch(value)) {
      return 'Please enter a valid name';
    }
    return null;
  }

  /// Validate password
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (value.length > 128) {
      return 'Password is too long';
    }
    return null;
  }

  /// Validate confirm password
  static String? validateConfirmPassword(
    String? value,
    String? originalPassword,
  ) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != originalPassword) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// Validate text with minimum length
  static String? validateMinLength(
    String? value,
    int minLength, {
    String fieldName = 'Field',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    if (value.trim().length < minLength) {
      return '$fieldName must be at least $minLength characters';
    }
    return null;
  }

  /// Validate text with maximum length
  static String? validateMaxLength(
    String? value,
    int maxLength, {
    String fieldName = 'Field',
  }) {
    if (value != null && value.trim().length > maxLength) {
      return '$fieldName must be no more than $maxLength characters';
    }
    return null;
  }

  /// Validate text with range
  static String? validateLength(
    String? value,
    int minLength,
    int maxLength, {
    String fieldName = 'Field',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    if (value.trim().length < minLength) {
      return '$fieldName must be at least $minLength characters';
    }
    if (value.trim().length > maxLength) {
      return '$fieldName must be no more than $maxLength characters';
    }
    return null;
  }

  /// Validate description/message with minimum length
  static String? validateDescription(
    String? value, {
    int minLength = 10,
    String fieldName = 'Description',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    if (value.trim().length < minLength) {
      return '$fieldName must be at least $minLength characters';
    }
    if (value.trim().length > 1000) {
      return '$fieldName is too long (maximum 1000 characters)';
    }
    return null;
  }

  /// Validate URL format (optional field)
  static String? validateUrl(String? value, {bool isRequired = false}) {
    if (value == null || value.trim().isEmpty) {
      return isRequired ? 'URL is required' : null;
    }

    final urlPattern = RegExp(
      r'^(https?:\/\/)?([\da-z\.-]+)\.([a-z\.]{2,6})([\/\w \.-]*)*\/?$',
      caseSensitive: false,
    );

    if (!urlPattern.hasMatch(value.trim())) {
      return 'Please enter a valid URL';
    }
    return null;
  }

  /// Validate numeric input
  static String? validateNumeric(
    String? value, {
    String fieldName = 'Field',
    bool isRequired = true,
  }) {
    if (value == null || value.trim().isEmpty) {
      return isRequired ? '$fieldName is required' : null;
    }

    final numericValue = double.tryParse(value.trim());
    if (numericValue == null) {
      return 'Please enter a valid number';
    }

    return null;
  }

  /// Validate price input
  static String? validatePrice(
    String? value, {
    double? minValue,
    double? maxValue,
  }) {
    if (value == null || value.trim().isEmpty) {
      return 'Price is required';
    }

    final price = double.tryParse(value.trim());
    if (price == null) {
      return 'Please enter a valid price';
    }

    if (price < 0) {
      return 'Price cannot be negative';
    }

    if (minValue != null && price < minValue) {
      return 'Price must be at least \$${minValue.toStringAsFixed(2)}';
    }

    if (maxValue != null && price > maxValue) {
      return 'Price cannot exceed \$${maxValue.toStringAsFixed(2)}';
    }

    return null;
  }

  /// Validate quantity input
  static String? validateQuantity(
    String? value, {
    int? minValue,
    int? maxValue,
  }) {
    if (value == null || value.trim().isEmpty) {
      return 'Quantity is required';
    }

    final quantity = int.tryParse(value.trim());
    if (quantity == null) {
      return 'Please enter a valid quantity';
    }

    if (quantity < 1) {
      return 'Quantity must be at least 1';
    }

    if (minValue != null && quantity < minValue) {
      return 'Quantity must be at least $minValue';
    }

    if (maxValue != null && quantity > maxValue) {
      return 'Quantity cannot exceed $maxValue';
    }

    return null;
  }

  /// Validate address field
  static String? validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Address is required';
    }
    if (value.trim().length < 5) {
      return 'Please enter a complete address';
    }
    if (value.trim().length > 200) {
      return 'Address is too long';
    }
    return null;
  }

  /// Validate postal/zip code
  static String? validatePostalCode(String? value, {bool isRequired = true}) {
    if (value == null || value.trim().isEmpty) {
      return isRequired ? 'Postal code is required' : null;
    }

    // Basic validation - adjust pattern based on your country requirements
    final postalPattern = RegExp(r'^[a-zA-Z0-9\s\-]{3,10}$');
    if (!postalPattern.hasMatch(value.trim())) {
      return 'Please enter a valid postal code';
    }

    return null;
  }

  /// Validate dropdown selection
  static String? validateDropdownSelection(
    String? value, {
    String fieldName = 'Option',
  }) {
    if (value == null || value.trim().isEmpty) {
      return 'Please select a $fieldName';
    }
    return null;
  }

  /// Validate card number (basic validation)
  static String? validateCardNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Card number is required';
    }

    // Remove spaces and non-digits
    final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');

    if (digitsOnly.length < 13 || digitsOnly.length > 19) {
      return 'Please enter a valid card number';
    }

    return null;
  }

  /// Validate CVV
  static String? validateCVV(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'CVV is required';
    }

    if (value.trim().length < 3 || value.trim().length > 4) {
      return 'Please enter a valid CVV';
    }

    if (!RegExp(r'^\d{3,4}$').hasMatch(value.trim())) {
      return 'CVV must contain only numbers';
    }

    return null;
  }

  /// Validate expiry date (MM/YY format)
  static String? validateExpiryDate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Expiry date is required';
    }

    final expiryPattern = RegExp(r'^(0[1-9]|1[0-2])\/\d{2}$');
    if (!expiryPattern.hasMatch(value.trim())) {
      return 'Please enter date in MM/YY format';
    }

    // Check if date is not in the past
    final parts = value.trim().split('/');
    final month = int.parse(parts[0]);
    final year = int.parse('20${parts[1]}');
    final expiryDate = DateTime(year, month);
    final currentDate = DateTime.now();

    if (expiryDate.isBefore(DateTime(currentDate.year, currentDate.month))) {
      return 'Card has expired';
    }

    return null;
  }
}
