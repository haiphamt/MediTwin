class AppValidators {
  /// Required field validator
  static String? required(String? value, {String message = 'Vui lòng nhập trường này.'}) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  /// Phone number validator (10 digits, only numbers)
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Số điện thoại không được để trống.';
    }
    
    // Remove all spaces for validation
    final cleanValue = value.replaceAll(' ', '');
    
    if (cleanValue.contains(RegExp(r'[a-zA-Z]'))) {
      return 'Số điện thoại chỉ được chứa số.';
    }
    
    if (!RegExp(r'^[0-9]+$').hasMatch(cleanValue)) {
      return 'Số điện thoại chỉ được chứa số.';
    }
    
    if (cleanValue.length != 10) {
      return 'Số điện thoại phải gồm đúng 10 chữ số.';
    }
    
    return null;
  }

  /// Email validator
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập email.';
    }
    
    final emailRegExp = RegExp(
      r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
    );
    
    if (!emailRegExp.hasMatch(value)) {
      return 'Email không hợp lệ.';
    }
    return null;
  }

  /// Username validator
  static String? username(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập tên đăng nhập.';
    }
    
    if (value.contains(' ')) {
      return 'Tên đăng nhập không hợp lệ.';
    }
    
    if (value.length < 3) {
      return 'Tên đăng nhập phải có ít nhất 3 ký tự.';
    }
    
    return null;
  }

  /// Password validator
  static String? password(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập mật khẩu.';
    }
    
    if (value.length < 8) {
      return 'Mật khẩu phải có ít nhất 8 ký tự.';
    }
    
    if (!RegExp(r'(?=.*[a-zA-Z])(?=.*\d)').hasMatch(value)) {
      return 'Mật khẩu phải chứa ít nhất một chữ cái và một chữ số.';
    }
    
    return null;
  }
  
  /// Confirm password validator
  static String? confirmPassword(String? value, String password) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng xác nhận mật khẩu.';
    }
    
    if (value != password) {
      return 'Mật khẩu xác nhận không khớp.';
    }
    
    return null;
  }
  
  /// OTP validator
  static String? otp(String? value, {int length = 6}) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập mã OTP.';
    }
    
    if (!RegExp(r'^[0-9]+$').hasMatch(value) || value.length != length) {
      return 'Mã OTP không hợp lệ.';
    }
    
    return null;
  }

  /// Positive number validator (quantity, weight, dose, etc)
  static String? positiveNumber(String? value, {String name = 'Giá trị', bool allowZero = false}) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập $name.';
    }
    
    final number = double.tryParse(value.trim());
    if (number == null) {
      return '$name phải là số.';
    }
    
    if (allowZero && number < 0) {
      return '$name không được âm.';
    } else if (!allowZero && number <= 0) {
      return '$name phải lớn hơn 0.';
    }
    
    return null;
  }
}
