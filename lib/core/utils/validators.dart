import 'extensions/string_extensions.dart';

/// Hàm validate dùng trực tiếp cho `validator:` của TextFormField/AppTextField.
/// Trả về null nếu hợp lệ, trả về message lỗi nếu không.
///
/// Cách dùng:
/// ```dart
/// AppTextField(
///   label: 'Email',
///   validator: Validators.email,
/// )
///
/// // Kết hợp nhiều validator:
/// validator: Validators.combine([Validators.required, Validators.email]),
/// ```
abstract final class Validators {
  static String? required(String? value, {String message = 'Trường này không được để trống'}) {
    if (value == null || value.isBlank) return message;
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.isBlank) return 'Vui lòng nhập email';
    if (!value.isValidEmail) return 'Email không hợp lệ';
    return null;
  }

  static String? vietnamesePhone(String? value) {
    if (value == null || value.isBlank) return 'Vui lòng nhập số điện thoại';
    if (!value.isValidVietnamesePhone) return 'Số điện thoại không hợp lệ';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isBlank) return 'Vui lòng nhập mật khẩu';
    if (!value.isStrongPassword) return 'Mật khẩu tối thiểu 8 ký tự, có chữ và số';
    return null;
  }

  static String? Function(String?) confirmPassword(String Function() getPassword) {
    return (value) {
      if (value == null || value.isBlank) return 'Vui lòng nhập lại mật khẩu';
      if (value != getPassword()) return 'Mật khẩu nhập lại không khớp';
      return null;
    };
  }

  static String? minLength(String? value, int min) {
    if (value == null || value.length < min) return 'Tối thiểu $min ký tự';
    return null;
  }

  /// Gộp nhiều validator, dừng ở lỗi đầu tiên gặp phải.
  static String? Function(String?) combine(List<String? Function(String?)> validators) {
    return (value) {
      for (final validator in validators) {
        final result = validator(value);
        if (result != null) return result;
      }
      return null;
    };
  }
}