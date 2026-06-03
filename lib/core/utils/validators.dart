import '../constants/app_constants.dart';

class Validators {
  Validators._();

  static String? phoneNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter your mobile number';
    }
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length != AppConstants.phoneNumberLength) {
      return 'Enter a valid ${AppConstants.phoneNumberLength}-digit mobile number';
    }
    return null;
  }

  static String? otp(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter OTP';
    }
    if (value.trim().length != AppConstants.otpLength) {
      return 'Enter ${AppConstants.otpLength}-digit OTP';
    }
    return null;
  }

  static String? requiredField(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? pincode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Pincode is required';
    }
    if (!RegExp(r'^\d{6}$').hasMatch(value.trim())) {
      return 'Enter a valid 6-digit pincode';
    }
    return null;
  }
}
