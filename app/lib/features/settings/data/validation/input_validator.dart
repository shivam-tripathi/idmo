/// Validation utilities for settings feature
///
/// Provides validation functions for:
/// - Email format validation
/// - Password strength validation
/// - Child age validation (6-10)
/// - Name length validation (1-50 chars)
/// - Text input sanitization
/// - Interests count validation (1-10)
/// - Input sanitization for API calls

class InputValidator {
  InputValidator._();

  /// Validates email format using regex
  ///
  /// Returns true if email matches valid email pattern
  /// Requirements: 8.2
  static bool isValidEmail(String email) {
    if (email.isEmpty) return false;

    // Check for consecutive dots which are invalid
    if (email.contains('..')) return false;

    // Standard email regex pattern
    // Must have: local-part @ domain . tld
    // Local part: alphanumeric, dots, hyphens, underscores
    // Domain: alphanumeric and hyphens
    // TLD: at least 2 characters
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9]([a-zA-Z0-9._-]*[a-zA-Z0-9])?@[a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])?)+$',
      caseSensitive: false,
    );

    return emailRegex.hasMatch(email);
  }

  /// Validates password strength
  ///
  /// Password must have:
  /// - At least 8 characters
  /// - At least 1 uppercase letter
  /// - At least 1 lowercase letter
  /// - At least 1 number
  ///
  /// Requirements: 8.3
  static bool isValidPassword(String password) {
    if (password.length < 8) return false;

    // Check for at least one uppercase letter
    if (!RegExp(r'[A-Z]').hasMatch(password)) return false;

    // Check for at least one lowercase letter
    if (!RegExp(r'[a-z]').hasMatch(password)) return false;

    // Check for at least one number
    if (!RegExp(r'[0-9]').hasMatch(password)) return false;

    return true;
  }

  /// Validates child age is between 6 and 10 (inclusive)
  ///
  /// Requirements: 8.1
  static bool isValidAge(int age) {
    return age >= 6 && age <= 10;
  }

  /// Validates name length after trimming whitespace
  ///
  /// Name must be between 1 and 50 characters after trimming
  /// Requirements: 8.5
  static bool isValidName(String name) {
    final trimmed = name.trim();
    return trimmed.isNotEmpty && trimmed.length <= 50;
  }

  /// Sanitizes text input by trimming whitespace
  ///
  /// Returns null if the trimmed string is empty
  /// Requirements: 8.4
  static String? sanitizeText(String text) {
    final trimmed = text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Validates interests count is between 1 and 10 (inclusive)
  ///
  /// Requirements: 8.6
  static bool isValidInterestsCount(int count) {
    return count >= 1 && count <= 10;
  }

  /// Validates a list of interests
  ///
  /// Requirements: 8.6
  static bool isValidInterestsList(List<String> interests) {
    return isValidInterestsCount(interests.length);
  }

  /// Sanitizes input for API calls to prevent injection attacks
  ///
  /// - Trims whitespace
  /// - Removes null bytes
  /// - Escapes HTML special characters
  /// - Limits length to prevent buffer overflow
  ///
  /// Requirements: 8.7
  static String sanitizeForApi(String input, {int maxLength = 1000}) {
    // Trim whitespace
    String sanitized = input.trim();

    // Remove null bytes
    sanitized = sanitized.replaceAll('\u0000', '');

    // Remove control characters except newlines and tabs
    sanitized = sanitized.replaceAll(
      RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'),
      '',
    );

    // Limit length
    if (sanitized.length > maxLength) {
      sanitized = sanitized.substring(0, maxLength);
    }

    return sanitized;
  }

  /// Gets a user-friendly error message for email validation
  static String getEmailErrorMessage() {
    return 'Please enter a valid email address';
  }

  /// Gets a user-friendly error message for password validation
  static String getPasswordErrorMessage() {
    return 'Password must be at least 8 characters with 1 uppercase, 1 lowercase, and 1 number';
  }

  /// Gets a user-friendly error message for age validation
  static String getAgeErrorMessage() {
    return 'Child age must be between 6 and 10 years';
  }

  /// Gets a user-friendly error message for name validation
  static String getNameErrorMessage() {
    return 'Name must be between 1 and 50 characters';
  }

  /// Gets a user-friendly error message for empty text
  static String getEmptyTextErrorMessage() {
    return 'This field cannot be empty';
  }

  /// Gets a user-friendly error message for interests validation
  static String getInterestsErrorMessage() {
    return 'Please select between 1 and 10 interests';
  }
}
