class AppValidators {
  /// Required field validator
  static String? required(String? value, {String message = 'Vui lÃ²ng nháº­p trÆ°á»ng nÃ y.'}) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  /// Phone number validator (10 digits, only numbers)
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Sá»‘ Ä‘iá»‡n thoáº¡i khÃ´ng Ä‘Æ°á»£c Ä‘á»ƒ trá»‘ng.';
    }
    
    // Remove all spaces for validation
    final cleanValue = value.replaceAll(' ', '');
    
    if (cleanValue.contains(RegExp(r'[a-zA-Z]'))) {
      return 'Sá»‘ Ä‘iá»‡n thoáº¡i chá»‰ Ä‘Æ°á»£c chá»©a sá»‘.';
    }
    
    if (!RegExp(r'^[0-9]+$').hasMatch(cleanValue)) {
      return 'Sá»‘ Ä‘iá»‡n thoáº¡i chá»‰ Ä‘Æ°á»£c chá»©a sá»‘.';
    }
    
    if (cleanValue.length != 10) {
      return 'Sá»‘ Ä‘iá»‡n thoáº¡i pháº£i gá»“m Ä‘Ãºng 10 chá»¯ sá»‘.';
    }
    
    return null;
  }

  /// Email validator
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lÃ²ng nháº­p email.';
    }
    
    final emailRegExp = RegExp(
      r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
    );
    
    if (!emailRegExp.hasMatch(value)) {
      return 'Email khÃ´ng há»£p lá»‡.';
    }
    return null;
  }

  /// Username validator
  static String? username(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lÃ²ng nháº­p tÃªn Ä‘Äƒng nháº­p.';
    }
    
    if (value.contains(' ')) {
      return 'TÃªn Ä‘Äƒng nháº­p khÃ´ng há»£p lá»‡.';
    }
    
    if (value.length < 3) {
      return 'TÃªn Ä‘Äƒng nháº­p pháº£i cÃ³ Ã­t nháº¥t 3 kÃ½ tá»±.';
    }
    
    return null;
  }

  /// Password validator
  static String? password(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lÃ²ng nháº­p máº­t kháº©u.';
    }
    
    if (value.length < 8) {
      return 'Máº­t kháº©u pháº£i cÃ³ Ã­t nháº¥t 8 kÃ½ tá»±.';
    }
    
    if (!RegExp(r'(?=.*[a-zA-Z])(?=.*\d)').hasMatch(value)) {
      return 'Máº­t kháº©u pháº£i chá»©a Ã­t nháº¥t má»™t chá»¯ cÃ¡i vÃ  má»™t chá»¯ sá»‘.';
    }
    
    return null;
  }
  
  /// Confirm password validator
  static String? confirmPassword(String? value, String password) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lÃ²ng xÃ¡c nháº­n máº­t kháº©u.';
    }
    
    if (value != password) {
      return 'Máº­t kháº©u xÃ¡c nháº­n khÃ´ng khá»›p.';
    }
    
    return null;
  }
  
  /// OTP validator
  static String? otp(String? value, {int length = 6}) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lÃ²ng nháº­p mÃ£ OTP.';
    }
    
    if (!RegExp(r'^[0-9]+$').hasMatch(value) || value.length != length) {
      return 'MÃ£ OTP khÃ´ng há»£p lá»‡.';
    }
    
    return null;
  }

  /// Positive number validator (quantity, weight, dose, etc)
  static String? positiveNumber(String? value, {String name = 'GiÃ¡ trá»‹', bool allowZero = false}) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lÃ²ng nháº­p $name.';
    }
    
    final number = double.tryParse(value.trim());
    if (number == null) {
      return '$name pháº£i lÃ  sá»‘.';
    }
    
    if (allowZero && number < 0) {
      return '$name khÃ´ng Ä‘Æ°á»£c Ã¢m.';
    } else if (!allowZero && number <= 0) {
      return '$name pháº£i lá»›n hÆ¡n 0.';
    }
    
    return null;
  }
}
