import 'package:flutter/material.dart';

/// Extension cho String — validate và transform text hay dùng.
/// Dùng cho validate ở AppTextField, hoặc check trước khi submit form.
extension StringExtensions on String {
  /// "" hoặc chỉ có khoảng trắng đều tính là rỗng.
  bool get isBlank => trim().isEmpty;
  bool get isNotBlank => !isBlank;

  bool get isValidEmail {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);
  }

  /// Số điện thoại VN: bắt đầu bằng 0 hoặc +84, theo sau 9 số.
  bool get isValidVietnamesePhone {
    return RegExp(r'^(0|\+84)[0-9]{9}$').hasMatch(replaceAll(' ', ''));
  }

  /// Tối thiểu 8 ký tự, có ít nhất 1 chữ và 1 số.
  bool get isStrongPassword {
    return RegExp(r'^(?=.*[A-Za-z])(?=.*\d).{8,}$').hasMatch(this);
  }

  /// "nguyễn văn a" -> "Nguyễn Văn A"
  String get toTitleCase {
    if (isBlank) return this;
    return trim().split(RegExp(r'\s+')).map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  /// "hello" -> "Hello" (chỉ viết hoa ký tự đầu, giữ nguyên phần còn lại)
  String get capitalizeFirst {
    if (isBlank) return this;
    return this[0].toUpperCase() + substring(1);
  }

  /// Bỏ dấu tiếng Việt — hữu ích khi search không dấu
  /// (VD: gõ "nguyen" vẫn tìm ra "Nguyễn").
  String get removeVietnameseDiacritics {
    const withDiacritics =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ'
        'ÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴÈÉẸẺẼÊỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠÙÚỤỦŨƯỪỨỰỬỮỲÝỴỶỸĐ';
    const withoutDiacritics =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd'
        'AAAAAAAAAAAAAAAAAEEEEEEEEEEEIIIIIOOOOOOOOOOOOOOOOOUUUUUUUUUUUYYYYYD';

    var result = this;
    for (var i = 0; i < withDiacritics.length; i++) {
      result = result.replaceAll(withDiacritics[i], withoutDiacritics[i]);
    }
    return result;
  }

  /// "0987654321" -> "0987***321" — che số điện thoại khi hiển thị.
  String get maskPhone {
    if (length < 7) return this;
    return '${substring(0, 4)}***${substring(length - 3)}';
  }

  /// Cắt chuỗi kèm "..." nếu dài hơn maxLength, tránh tràn UI.
  String truncate(int maxLength) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}...';
  }

  TimeOfDay get timeFromString {
    final parts = split(':');
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }
}