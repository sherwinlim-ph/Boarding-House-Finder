/// Input validation helpers for StayFinder forms.
abstract final class AppValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[\w\.\+\-]+@([\w\-]+\.)+[\w\-]{2,}$',
  );

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your student email address.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) {
      return 'Please enter your password.';
    }
    if (text.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) {
      return 'Please confirm your password.';
    }
    if (value != original) {
      return 'Passwords do not match.';
    }
    return null;
  }

  static String? requiredField(String? value, String fieldName) {
    if ((value ?? '').trim().isEmpty) {
      return 'Please enter your $fieldName.';
    }
    return null;
  }
}
