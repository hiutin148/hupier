import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Extension cho DateTime — format kiểu VN và các phép so sánh hay dùng.
/// Hợp với app chấm công: check trùng ngày, tính khoảng giờ làm.
extension DateTimeExtensions on DateTime {
  /// 17/07/2026
  String get toDdMmYyyy => DateFormat('dd/MM/yyyy').format(this);

  /// 17/07/2026 08:30
  String get toDdMmYyyyHm => DateFormat('dd/MM/yyyy HH:mm').format(this);

  /// 08:30
  String get toHm => DateFormat('HH:mm').format(this);

  /// Thứ Sáu, 17 tháng 7
  String get toVietnameseWeekdayDate =>
      DateFormat('EEEE, d MMMM', 'vi').format(this);

  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  bool get isToday => isSameDay(DateTime.now());

  bool get isPast => isBefore(DateTime.now());

  bool get isFuture => isAfter(DateTime.now());

  /// 00:00:00 của ngày — hữu ích khi query "chấm công trong ngày X".
  DateTime get startOfDay => DateTime(year, month, day);

  /// 23:59:59 của ngày.
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);

  /// Thứ 2 đầu tuần (theo chuẩn VN, tuần bắt đầu từ thứ 2).
  DateTime get startOfWeek => subtract(Duration(days: weekday - 1)).startOfDay;

  DateTime get startOfMonth => DateTime(year, month);

  DateTime get endOfMonth => DateTime(year, month + 1, 0, 23, 59, 59, 999);

  /// Số giờ chênh lệch dạng số thập phân — dùng để tính công/OT.
  /// VD: checkOutTime.hoursDifferenceFrom(checkInTime) -> 8.5
  double hoursDifferenceFrom(DateTime other) {
    return difference(other).inMinutes / 60;
  }

  /// "5 phút trước" / "2 giờ trước" / "3 ngày trước" — cho activity feed.
  String get timeAgo {
    final diff = DateTime.now().difference(this);
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return '${diff.inHours} giờ trước';
    if (diff.inDays < 30) return '${diff.inDays} ngày trước';
    return toDdMmYyyy;
  }
}

extension TimeOfDayExt on TimeOfDay {
  String get formatTime {
    return '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
  }
}
