import 'package:flutter/material.dart';

/// Loại giao dịch - khớp với CHECK constraint của cột transactions.type trong DB.
enum TransactionType {
  income,
  expense;

  /// Chuyển từ String lưu trong DB sang enum.
  /// Dùng cho Model khi đọc dữ liệu ra (fromMap).
  static TransactionType fromDb(String value) {
    return TransactionType.values.firstWhere(
          (e) => e.name == value,
      orElse: () => throw ArgumentError('Unknown TransactionType: $value'),
    );
  }

  /// Chuyển từ enum sang String để lưu vào DB.
  /// Dùng cho Model khi ghi dữ liệu xuống (toMap).
  String toDb() => name;

  /// Tên hiển thị tiếng Việt cho UI.
  String get displayName => switch (this) {
    TransactionType.income => 'Thu nhập',
    TransactionType.expense => 'Chi tiêu',
  };

  /// Icon Material cho loại giao dịch.
  IconData get icon => switch (this) {
    TransactionType.income => Icons.arrow_downward,
    TransactionType.expense => Icons.arrow_upward,
  };

  /// Màu chủ đạo cho loại giao dịch.
  Color get color => switch (this) {
    TransactionType.income => Color(0XFF4CAF50), // Green
    TransactionType.expense => Color(0XFFF44336), // Red
  };
}