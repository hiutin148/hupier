import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Chứa các màu/style NẰM NGOÀI các slot chuẩn của ColorScheme
/// (không phải primary/secondary/tertiary/error/surface...).
///
/// VD: màu trạng thái chấm công, màu success/warning/info riêng của
/// design — những thứ Material 3 không có slot tương ứng.
///
/// KHÔNG nhét những màu này vào colorScheme.tertiary hay .error chỉ vì
/// "có chỗ dùng" — sai ý nghĩa semantic, dễ vỡ khi Material đổi cách
/// dùng slot đó (VD: SnackBar mặc định dùng colorScheme.error khi lỗi).
///
/// Cách dùng trong widget:
/// ```dart
/// final extra = Theme.of(context).extension<AppColorsExtension>()!;
/// Container(color: extra.success)
/// ```
/// Hoặc gọn hơn qua extension getter ở dưới file này:
/// ```dart
/// Container(color: context.appColors.success)
/// ```
@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  const AppColorsExtension({
    required this.success,
    required this.warning,
    required this.info,
  });

  final Color success;
  final Color warning;
  final Color info;

  static const light = AppColorsExtension(
    success: AppColors.success,
    warning: AppColors.warning,
    info: AppColors.info,
  );

  // Nếu dark mode cần màu khác (thường là bản nhạt hơn để đỡ chói mắt),
  // chỉnh giá trị ở đây. Hiện tại dùng chung với light vì semantic color
  // thường không cần đổi nhiều giữa 2 mode.
  static const dark = light;

  @override
  AppColorsExtension copyWith({
    Color? success,
    Color? warning,
    Color? info,
  }) {
    return AppColorsExtension(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
    );
  }

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) return this;
    return AppColorsExtension(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}

/// Getter tiện dùng, tránh phải gõ `.extension<AppColorsExtension>()!`
/// lặp lại mỗi lần cần dùng.
extension AppColorsContextX on BuildContext {
  AppColorsExtension get appColors => Theme.of(this).extension<AppColorsExtension>()!;
}