import 'package:flutter/material.dart';

/// Loại ví - khớp với CHECK constraint của cột accounts.type trong DB.
enum AccountType {
  cash,
  bank,
  ewallet;

  /// Chuyển từ String lưu trong DB sang enum.
  /// Dùng cho Model khi đọc dữ liệu ra (fromMap).
  static AccountType fromDb(String value) {
    return AccountType.values.firstWhere(
          (e) => e.name == value,
      orElse: () => throw ArgumentError('Unknown AccountType: $value'),
    );
  }

  /// Chuyển từ enum sang String để lưu vào DB.
  /// Dùng cho Model khi ghi dữ liệu xuống (toMap).
  String toDb() => name;

  /// Tên hiển thị tiếng Việt cho UI.
  String get displayName => switch (this) {
    AccountType.cash => 'Tiền mặt',
    AccountType.bank => 'Ngân hàng',
    AccountType.ewallet => 'Ví điện tử',
  };

  /// Tên icon Material (dùng với package material_symbols_icons hoặc
  /// map thủ công sang Icons.xxx trong widget). Không lưu vào DB - đây là
  /// thuộc tính hiển thị suy ra từ loại ví, không phải dữ liệu người dùng.
  IconData get icon => switch (this) {
    AccountType.cash => Icons.money,
    AccountType.bank => Icons.comment_bank,
    AccountType.ewallet => Icons.wallet,
  };

  /// Màu chủ đạo cho icon/badge, khớp với mockup UI (cash/bank/ewallet).
  Color get color => switch (this) {
    AccountType.cash => Color(0XFF5B9BD5),
    AccountType.bank => Color(0XFF639922),
    AccountType.ewallet => Color(0XFFEF9F27),
  };
}