import 'package:dartz/dartz.dart';
import '../error/failures.dart';

/// Interface chuẩn cho 1 usecase — CHỈ tạo usecase khi có logic nghiệp vụ
/// thật sự (kết hợp nhiều repository, validate, transform data...).
/// Nếu chỉ gọi thẳng 1 hàm repository không biến đổi gì thì gọi
/// repository trực tiếp từ BLoC/Controller, không cần bọc qua usecase.
///
/// [Type] : kiểu dữ liệu trả về khi thành công.
/// [Params]: kiểu tham số đầu vào. Dùng [NoParams] nếu không cần tham số.
///
/// Cách dùng:
/// ```dart
/// class CheckInUseCase implements UseCase<Attendance, CheckInParams> {
///   CheckInUseCase(this._attendanceRepo, this._locationRepo);
///
///   final AttendanceRepository _attendanceRepo;
///   final LocationRepository _locationRepo;
///
///   @override
///   Future<Either<Failure, Attendance>> call(CheckInParams params) async {
///     final locationResult = await _locationRepo.getCurrentLocation();
///     return locationResult.fold(
///       (failure) => Left(failure),
///       (location) => _attendanceRepo.checkIn(
///         employeeId: params.employeeId,
///         location: location,
///       ),
///     );
///   }
/// }
///
/// // Gọi trong BLoC:
/// final result = await _checkInUseCase(CheckInParams(employeeId: id));
/// ```
abstract interface class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

/// Dùng cho usecase trả về Stream thay vì Future
/// (VD: theo dõi trạng thái chấm công realtime).
abstract interface class StreamUseCase<T, Params> {
  Stream<Either<Failure, T>> call(Params params);
}

/// Dùng khi usecase không cần tham số đầu vào.
/// Extends Equatable-free vì không có field nào để so sánh.
///
/// VD: `class GetTodayAttendanceUseCase implements UseCase<Attendance, NoParams>`
final class NoParams {
  const NoParams();
}