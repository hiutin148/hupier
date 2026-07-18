import 'package:dio/dio.dart';
import 'exceptions.dart';

/// Convert `DioException` (do Retrofit/Dio ném ra) sang `AppException`
/// cụ thể của app. Gọi hàm này trong catch block ở remote datasource,
/// KHÔNG để DioException lọt lên repository/domain layer.
///
/// Cách dùng trong datasource:
/// ```dart
/// try {
///   final res = await _api.getProfile();
///   return res;
/// } on DioException catch (e) {
///   throw mapDioException(e);
/// }
/// ```
AppException mapDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return const TimeoutException();

    case DioExceptionType.connectionError:
      return const NetworkException();

    case DioExceptionType.badCertificate:
      return const NetworkException('Chứng chỉ bảo mật không hợp lệ');

    case DioExceptionType.cancel:
      return const UnknownException('Yêu cầu đã bị hủy');

    case DioExceptionType.badResponse:
      return _mapStatusCode(e);

    case DioExceptionType.unknown:
      return const NetworkException();
  }
}

AppException _mapStatusCode(DioException e) {
  final statusCode = e.response?.statusCode;
  final data = e.response?.data;
  final serverMessage = _extractMessage(data);

  switch (statusCode) {
    case 401:
      return UnauthorizedException(serverMessage ?? 'Phiên đăng nhập đã hết hạn');
    case 403:
      return ForbiddenException(serverMessage ?? 'Bạn không có quyền truy cập');
    case 404:
      return NotFoundException(serverMessage ?? 'Không tìm thấy dữ liệu');
    case 422:
      return ValidationException(
        serverMessage ?? 'Dữ liệu không hợp lệ',
        fieldErrors: _extractFieldErrors(data),
      );
    default:
      return ServerException(
        serverMessage ?? 'Lỗi từ server ($statusCode)',
        statusCode: statusCode,
      );
  }
}

/// Backend thường trả về dạng {"message": "..."} hoặc {"error": "..."}
/// — chỉnh lại key cho khớp format thật của API bạn.
String? _extractMessage(dynamic data) {
  if (data is Map<String, dynamic>) {
    return data['message'] as String? ?? data['error'] as String?;
  }
  return null;
}

/// Backend trả lỗi field dạng {"errors": {"email": "đã tồn tại"}}
/// — chỉnh lại theo format thật của API bạn.
Map<String, String> _extractFieldErrors(dynamic data) {
  if (data is Map<String, dynamic> && data['errors'] is Map) {
    final errors = data['errors'] as Map;
    return errors.map((k, v) => MapEntry(k.toString(), v.toString()));
  }
  return const {};
}