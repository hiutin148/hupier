import 'package:intl/intl.dart';

/// Extension cho num — format tiền tệ và số hay dùng trong UI.
extension NumExtensions on num {
  /// 1500000 -> "1.500.000₫"
  String get toVnd {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0);
    return formatter.format(this);
  }

  /// 1500000 -> "1.500.000" (không kèm ký hiệu tiền tệ)
  String get toThousandsSeparator {
    return NumberFormat('#,###', 'vi_VN').format(this);
  }

  /// 8.5 (giờ) -> "8h30" — hợp hiển thị StatCard giờ công/OT.
  String get toHoursMinutes {
    final h = truncate();
    final m = ((this - h) * 60).round();
    if (m == 0) return '${h}h';
    return '${h}h${m.toString().padLeft(2, '0')}';
  }

  /// Giới hạn giá trị trong khoảng [min, max] — hay dùng cho progress bar %.
  num clampValue(num min, num max) => this < min ? min : (this > max ? max : this);
}