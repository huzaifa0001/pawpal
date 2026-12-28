import '../constants/app_constants.dart';

/// Form rules. Each returns an error message, or null when the value is fine.
class Validators {
  const Validators._();

  static final RegExp _email = RegExp(r'^[\w.+-]+@([\w-]+\.)+[A-Za-z]{2,}$');

  static String? Function(String?) required(String field, {int max = 40}) {
    return (value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty) return '$field is required';
      if (text.length > max) return 'Keep it under $max characters';
      return null;
    };
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email is required';
    if (!_email.hasMatch(text)) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Password is required';
    if (text.length < AppConstants.minPasswordLength) {
      return 'Use at least ${AppConstants.minPasswordLength} characters';
    }
    return null;
  }

  static String? inviteCode(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Invite code is required';
    if (text.length != AppConstants.inviteCodeLength) {
      return 'The code has ${AppConstants.inviteCodeLength} characters';
    }
    return null;
  }

  static String? age(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Age is required';
    final number = int.tryParse(text);
    if (number == null || number < 0 || number > 100) {
      return 'Enter 0 to 100';
    }
    return null;
  }
}
