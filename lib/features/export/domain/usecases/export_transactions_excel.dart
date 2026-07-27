import 'package:dartz/dartz.dart';
import 'package:hupier/core/error/failures.dart';
import 'package:hupier/core/usecase/usecase.dart';
import 'package:hupier/features/export/data/services/export_service.dart';
import 'package:hupier/features/export/domain/entities/export_params.dart';

class ExportTransactionsCsv implements UseCase<String, ExportParams> {
  final ExportService _service;

  ExportTransactionsCsv(this._service);

  @override
  Future<Either<Failure, String>> call(ExportParams params) async {
    try {
      final path = await _service.exportCsv(params);
      return Right(path);
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
