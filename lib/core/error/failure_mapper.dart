import 'exceptions.dart';
import 'failures.dart';

/// Convert `AppException` (data layer) sang `Failure` (domain layer).
/// Đây là bước bắt buộc trong mọi repository impl — domain/UI
/// không bao giờ nên thấy exception, chỉ thấy Failure.
///
/// Cách dùng trong repository impl:
/// ```dart
/// @override
/// Future<Either<Failure, Attendance>> checkIn() async {
///   try {
///     final remote = await _remoteDataSource.checkIn();
///     await _localDataSource.cacheAttendance(remote);
///     return Right(remote.toEntity());
///   } on AppException catch (e) {
///     return Left(mapExceptionToFailure(e));
///   }
/// }
/// ```
Failure mapExceptionToFailure(AppException exception) {
  return switch (exception) {
    ServerException e => ServerFailure(e.message),
    NetworkException e => NetworkFailure(e.message),
    TimeoutException e => TimeoutFailure(e.message),
    UnauthorizedException e => UnauthorizedFailure(e.message),
    ForbiddenException e => ForbiddenFailure(e.message),
    NotFoundException e => NotFoundFailure(e.message),
    ValidationException e => ValidationFailure(e.message, fieldErrors: e.fieldErrors),
    DatabaseException e => CacheFailure(e.message),
    CacheException e => CacheFailure(e.message),
    UnknownException e => UnknownFailure(e.message),
  };
}