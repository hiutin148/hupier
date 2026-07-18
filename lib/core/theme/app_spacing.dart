/// Khoảng cách chuẩn dùng chung — tránh viết `SizedBox(height: 13)`,
/// `SizedBox(height: 17)` rải rác khắp app khiến UI không đều.
/// Theo thang bội số của 4, chuẩn design system phổ biến.
abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
}

/// Bo góc chuẩn dùng chung cho Card, Button, TextField, BottomSheet...
abstract final class AppRadius {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const full = 999.0;
}