/// Exception dùng ở DATA LAYER (datasource, repository impl).
/// Được throw ra khi có lỗi cụ thể (API, DB, cache...),
/// sau đó repository sẽ catch và map sang Failure (domain layer)
/// để trả về cho UI qua Either<Failure, T>.
library;

/// Base class cho tất cả exception trong app — để có thể catch chung
/// bằng `on AppException catch (e)` khi cần.
sealed class AppException implements Exception {
  const AppException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => '$runtimeType: $message';
}

// ---------------------------------------------------------------------------
// Network / Server (Dio, Retrofit)
// ---------------------------------------------------------------------------

/// Lỗi từ server trả về (4xx, 5xx) — có statusCode kèm theo.
class ServerException extends AppException {
  const ServerException(super.message, {super.statusCode});
}

/// Không có kết nối mạng / không gọi được tới server.
class NetworkException extends AppException {
  const NetworkException([super.message = 'Không có kết nối mạng']);
}

/// Request quá thời gian chờ (connect/send/receive timeout).
class TimeoutException extends AppException {
  const TimeoutException([super.message = 'Kết nối quá thời gian chờ']);
}

/// Token hết hạn / chưa đăng nhập — 401.
class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Phiên đăng nhập đã hết hạn'])
      : super(statusCode: 401);
}

/// Không có quyền truy cập — 403.
class ForbiddenException extends AppException {
  const ForbiddenException([super.message = 'Bạn không có quyền truy cập'])
      : super(statusCode: 403);
}

/// Không tìm thấy resource — 404.
class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Không tìm thấy dữ liệu'])
      : super(statusCode: 404);
}

/// Lỗi validate dữ liệu gửi lên (422), kèm map lỗi theo field
/// (hữu ích khi backend trả lỗi form dạng {"email": "đã tồn tại"}).
class ValidationException extends AppException {
  const ValidationException(
      super.message, {
        this.fieldErrors = const {},
      }) : super(statusCode: 422);

  final Map<String, String> fieldErrors;
}

// ---------------------------------------------------------------------------
// Local storage (sqflite / drift / SharedPreferences)
// ---------------------------------------------------------------------------

/// Lỗi thao tác với local database (sqflite): insert/update/delete/query
/// thất bại do constraint, schema, hoặc lỗi I/O.
class DatabaseException extends AppException {
  const DatabaseException(super.message);
}

/// Không tìm thấy record trong local DB (khác NotFoundException của API).
class RecordNotFoundException extends DatabaseException {
  const RecordNotFoundException([super.message = 'Không tìm thấy bản ghi']);
}

/// Lỗi cache nói chung (đọc/ghi SharedPreferences, secure storage...).
class CacheException extends AppException {
  const CacheException([super.message = 'Lỗi đọc/ghi dữ liệu cục bộ']);
}

// ---------------------------------------------------------------------------
// Khác
// ---------------------------------------------------------------------------

/// Lỗi không xác định / chưa được map cụ thể — dùng làm fallback,
/// KHÔNG dùng để throw chủ động, chỉ dùng khi catch (e) không rõ loại.
class UnknownException extends AppException {
  const UnknownException([super.message = 'Đã có lỗi không xác định xảy ra']);
}