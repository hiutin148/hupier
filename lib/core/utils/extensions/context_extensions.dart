import 'package:flutter/material.dart';

/// Extension cho BuildContext — rút gọn các cú pháp hay gõ lặp lại.
/// Giúp code trong widget ngắn hơn, đỡ phải `Theme.of(context)...` dài dòng.
extension BuildContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;

  Size get screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;

  /// Vùng bị che bởi status bar/notch/bàn phím — hữu ích khi tự làm
  /// padding cho bottom sheet phía trên bàn phím.
  EdgeInsets get viewInsets => MediaQuery.viewInsetsOf(this);
  EdgeInsets get safePadding => MediaQuery.paddingOf(this);

  bool get isKeyboardOpen => viewInsets.bottom > 0;

  /// < 600 logical pixel coi là mobile — dùng để responsive nhẹ
  /// (VD: đổi GridView.crossAxisCount giữa điện thoại và tablet).
  bool get isMobile => screenWidth < 600;
  bool get isTablet => screenWidth >= 600;

  /// Ẩn bàn phím đang mở, gọi khi tap ra ngoài TextField.
  void hideKeyboard() => FocusScope.of(this).unfocus();

  /// context.push(NextPage()) thay vì Navigator.of(context).push(MaterialPageRoute(...))
  Future<T?> push<T>(Widget page) {
    return Navigator.of(this).push<T>(MaterialPageRoute(builder: (_) => page));
  }

  void pop<T>([T? result]) => Navigator.of(this).pop(result);
}