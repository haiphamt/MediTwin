import 'package:flutter/widgets.dart';
import '../../l10n/app_localizations.dart';

class AppValidators {
  /// Required field validator
  static String? required(
    String? value, {
    String? message,
    BuildContext? context,
  }) {
    if (value == null || value.trim().isEmpty) {
      if (message != null) return message;
      if (context != null) {
        return AppLocalizations.of(context)?.valRequired ??
            'Vui lòng nhập trường này.';
      }
      return 'Vui lòng nhập trường này.';
    }
    return null;
  }

  /// Phone number validator (10 digits, only numbers)
  static String? phone(String? value, [BuildContext? context]) {
    final l10n = context != null ? AppLocalizations.of(context) : null;
    if (value == null || value.trim().isEmpty) {
      return l10n?.valPhoneEmpty ?? 'Số điện thoại không được để trống.';
    }

    // Remove all spaces for validation
    final cleanValue = value.replaceAll(' ', '');

    if (cleanValue.contains(RegExp(r'[a-zA-Z]')) ||
        !RegExp(r'^[0-9]+$').hasMatch(cleanValue)) {
      return l10n?.valPhoneDigitsOnly ?? 'Số điện thoại chỉ được chứa số.';
    }

    if (cleanValue.length != 10) {
      return l10n?.valPhoneLength ?? 'Số điện thoại phải gồm đúng 10 chữ số.';
    }

    return null;
  }

  /// Email validator
  static String? email(String? value, [BuildContext? context]) {
    final l10n = context != null ? AppLocalizations.of(context) : null;
    if (value == null || value.trim().isEmpty) {
      return l10n?.valEmailEmpty ?? 'Vui lòng nhập địa chỉ email.';
    }

    final emailRegExp = RegExp(r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+');

    if (!emailRegExp.hasMatch(value)) {
      return l10n?.valEmailInvalid ?? 'Địa chỉ email không hợp lệ.';
    }
    return null;
  }

  /// Username validator
  static String? username(String? value, [BuildContext? context]) {
    final l10n = context != null ? AppLocalizations.of(context) : null;
    if (value == null || value.trim().isEmpty) {
      return l10n?.valUsernameEmpty ?? 'Vui lòng nhập tên đăng nhập.';
    }

    if (value.contains(' ')) {
      return l10n?.valUsernameInvalid ??
          'Tên đăng nhập không được chứa khoảng trắng.';
    }

    if (value.length < 3) {
      return l10n?.valUsernameLength ??
          'Tên đăng nhập phải có ít nhất 3 ký tự.';
    }

    return null;
  }

  /// Password validator
  static String? password(String? value, [BuildContext? context]) {
    final l10n = context != null ? AppLocalizations.of(context) : null;
    if (value == null || value.trim().isEmpty) {
      return l10n?.valPasswordEmpty ?? 'Vui lòng nhập mật khẩu.';
    }

    if (value.length < 8) {
      return l10n?.valPasswordLength ?? 'Mật khẩu phải có ít nhất 8 ký tự.';
    }

    if (!RegExp(r'(?=.*[a-zA-Z])(?=.*\d)').hasMatch(value)) {
      return l10n?.valPasswordComplexity ??
          'Mật khẩu phải chứa ít nhất một chữ cái và một chữ số.';
    }

    return null;
  }

  /// Confirm password validator
  static String? confirmPassword(
    String? value,
    String password, [
    BuildContext? context,
  ]) {
    final l10n = context != null ? AppLocalizations.of(context) : null;
    if (value == null || value.trim().isEmpty) {
      return l10n?.valConfirmPasswordEmpty ?? 'Vui lòng xác nhận lại mật khẩu.';
    }

    if (value != password) {
      return l10n?.valConfirmPasswordMismatch ??
          'Mật khẩu xác nhận không khớp.';
    }

    return null;
  }

  /// OTP validator
  static String? otp(String? value, {int length = 6, BuildContext? context}) {
    final l10n = context != null ? AppLocalizations.of(context) : null;
    if (value == null || value.trim().isEmpty) {
      return l10n?.valOtpEmpty ?? 'Vui lòng nhập mã OTP.';
    }

    if (!RegExp(r'^[0-9]+$').hasMatch(value) || value.length != length) {
      return l10n?.valOtpInvalid ?? 'Mã OTP không hợp lệ.';
    }

    return null;
  }

  /// Positive number validator (quantity, weight, dose, etc)
  static String? positiveNumber(
    String? value, {
    String name = 'Giá trị',
    bool allowZero = false,
    BuildContext? context,
  }) {
    final l10n = context != null ? AppLocalizations.of(context) : null;
    if (value == null || value.trim().isEmpty) {
      return l10n?.valPositiveNumberEmpty ?? 'Vui lòng nhập $name.';
    }

    final number = double.tryParse(value.trim());
    if (number == null) {
      return l10n?.valPositiveNumberNotNum ?? '$name phải là chữ số.';
    }

    if (allowZero && number < 0) {
      return l10n?.valPositiveNumberNegative ?? '$name không được âm.';
    } else if (!allowZero && number <= 0) {
      return l10n?.valPositiveNumberZero ?? '$name phải lớn hơn 0.';
    }

    return null;
  }
}
