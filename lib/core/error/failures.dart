import 'package:equatable/equatable.dart';

/// Failure dùng ở DOMAIN LAYER — đây là thứ UseCase/Repository trả về
/// cho UI, KHÔNG phải exception. UI chỉ nên biết Failure, không bao giờ
/// nên bắt exception trực tiếp.
///
/// Dùng chung với package `dartz`/`fpdart`:
/// ```dart
/// Future<Either<Failure, User>> getUser(String id);
/// ```
///
/// Extends Equatable để so sánh 2 Failure bằng nhau trong test/BLoC state
/// mà không cần override == và hashCode thủ công.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Lỗi từ server, vui lòng thử lại']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Không có kết nối mạng']);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = 'Kết nối quá thời gian chờ']);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'Phiên đăng nhập đã hết hạn']);
}

class ForbiddenFailure extends Failure {
  const ForbiddenFailure([super.message = 'Bạn không có quyền truy cập']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Không tìm thấy dữ liệu']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(
      super.message, {
        this.fieldErrors = const {},
      });

  final Map<String, String> fieldErrors;

  @override
  List<Object?> get props => [message, fieldErrors];
}

/// Lỗi liên quan tới local DB (sqflite) hoặc cache.
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Lỗi đọc/ghi dữ liệu cục bộ']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Đã có lỗi không xác định xảy ra']);
}