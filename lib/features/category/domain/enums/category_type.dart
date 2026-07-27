import 'package:flutter/material.dart';

/// Loại danh mục - khớp với CHECK constraint của cột categories.type trong DB.
enum CategoryType {
  income,
  expense;

  /// Chuyển từ String lưu trong DB sang enum.
  /// Dùng cho Model khi đọc dữ liệu ra (fromMap).
  static CategoryType fromDb(String value) {
    return CategoryType.values.firstWhere(
          (e) => e.name == value,
      orElse: () => throw ArgumentError('Unknown CategoryType: $value'),
    );
  }

  /// Chuyển từ enum sang String để lưu vào DB.
  /// Dùng cho Model khi ghi dữ liệu xuống (toMap).
  String toDb() => name;

  /// Tên hiển thị tiếng Việt cho UI.
  String get displayName => switch (this) {
    CategoryType.income => 'Thu nhập',
    CategoryType.expense => 'Chi tiêu',
  };

  /// Icon Material cho loại danh mục.
  IconData get icon => switch (this) {
    CategoryType.income => Icons.arrow_downward,
    CategoryType.expense => Icons.arrow_upward,
  };

  /// Màu chủ đạo cho loại danh mục.
  Color get color => switch (this) {
    CategoryType.income => Color(0XFF4CAF50), // Green
    CategoryType.expense => Color(0XFFF44336), // Red
  };
}