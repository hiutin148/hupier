import 'package:flutter/material.dart';

/// Bảng màu gốc của app — chỉ định nghĩa giá trị màu ở đây,
/// KHÔNG dùng trực tiếp trong widget. Trong widget luôn dùng
/// `Theme.of(context).colorScheme.xxx` (xem app_theme.dart) để
/// tự động đổi theo light/dark mode.
///
/// File này chỉ nên được import bởi app_theme.dart, hoặc ở những chỗ
/// hiếm hoi không có BuildContext (VD: splash screen native, notification icon).
abstract final class AppColors {
  // Brand
  static const primary = Color(0xFF2F6FED);
  static const primaryDark = Color(0xFF1B4FC4);
  static const secondary = Color(0xFF00B8A9);

  // Semantic — dùng cho status chấm công, thông báo
  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFF59E0B);
  static const error = Color(0xFFEF4444);
  static const info = Color(0xFF3B82F6);

  // Neutral - Light
  static const lightBackground = Color(0xFFF7F8FA);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceVariant = Color(0xFFEFF1F4);
  static const lightOutline = Color(0xFFD9DDE3);
  static const lightOnSurface = Color(0xFF1A1C1E);
  static const lightOnSurfaceVariant = Color(0xFF6B7280);

  // Neutral - Dark
  static const darkBackground = Color(0xFF121316);
  static const darkSurface = Color(0xFF1C1E21);
  static const darkSurfaceVariant = Color(0xFF2A2D31);
  static const darkOutline = Color(0xFF3A3D42);
  static const darkOnSurface = Color(0xFFE7E9EC);
  static const darkOnSurfaceVariant = Color(0xFF9CA3AF);

  // Trạng thái chấm công — dùng cho StatCard, calendar tile...
  static const attendanceOnTime = success;
  static const attendanceLate = warning;
  static const attendanceAbsent = error;
  static const attendanceOvertime = Color(0xFF8B5CF6);
}