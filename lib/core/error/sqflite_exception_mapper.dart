import 'package:sqflite/sqflite.dart' as sqflite;
import 'exceptions.dart';

/// Convert lỗi từ `sqflite` sang `AppException` cụ thể của app.
/// Gọi trong catch block ở local datasource, tương tự [mapDioException]
/// nhưng cho tầng local DB.
///
/// Cách dùng trong local datasource:
/// ```dart
/// try {
///   final db = await _dbHelper.database;
///   await db.insert('attendance', row.toMap());
/// } on sqflite.DatabaseException catch (e) {
///   throw mapSqfliteException(e);
/// } catch (e) {
///   throw CacheException(e.toString());
/// }
/// ```
AppException mapSqfliteException(sqflite.DatabaseException e) {
  if (e.isUniqueConstraintError()) {
    return const DatabaseException('Dữ liệu đã tồn tại (trùng khóa)');
  }
  if (e.isNoSuchTableError()) {
    return const DatabaseException('Bảng dữ liệu không tồn tại — cần migrate DB');
  }
  if (e.isSyntaxError()) {
    return const DatabaseException('Câu lệnh SQL không hợp lệ');
  }
  if (e.isReadOnlyError()) {
    return const DatabaseException('Không thể ghi dữ liệu (DB đang ở chế độ chỉ đọc)');
  }
  if (e.isOpenFailedError()) {
    return const DatabaseException('Không thể mở database');
  }
  if (e.isDatabaseClosedError()) {
    return const DatabaseException('Database đã đóng');
  }
  return DatabaseException(e.toString());
}

/// Helper để lấy 1 record bắt buộc phải tồn tại (VD: query by id).
/// Nếu `query()` trả về rỗng thì ném [RecordNotFoundException]
/// thay vì để null lan truyền lên domain layer.
T requireRecord<T>(T? record, {String? message}) {
  if (record == null) {
    throw RecordNotFoundException(message ?? 'Không tìm thấy bản ghi');
  }
  return record;
}