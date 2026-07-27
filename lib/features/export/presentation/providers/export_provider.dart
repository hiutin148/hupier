import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hupier/features/account/domain/entities/account.dart';
import 'package:hupier/features/account/presentation/providers/account/account_provider.dart';
import 'package:hupier/features/account/presentation/providers/account/account_state.dart';
import 'package:hupier/features/category/domain/entities/category.dart';
import 'package:hupier/features/category/presentation/providers/category/category_provider.dart';
import 'package:hupier/features/category/presentation/providers/category/category_state.dart';
import 'package:hupier/features/export/data/services/export_service.dart';
import 'package:hupier/features/export/domain/entities/export_format.dart';
import 'package:hupier/features/export/domain/entities/export_params.dart';
import 'package:hupier/features/export/domain/usecases/export_transactions_excel.dart';
import 'package:hupier/features/export/domain/usecases/export_transactions_pdf.dart';
import 'package:hupier/features/transaction/domain/entities/transaction.dart';
import 'package:hupier/features/transaction/presentation/providers/transaction/transaction_provider.dart';
import 'package:hupier/features/transaction/presentation/providers/transaction/transaction_state.dart';

final exportServiceProvider = Provider((ref) => ExportService());

final exportCsvUseCaseProvider = Provider(
  (ref) => ExportTransactionsCsv(ref.watch(exportServiceProvider)),
);

final exportPdfUseCaseProvider = Provider(
  (ref) => ExportTransactionsPdf(ref.watch(exportServiceProvider)),
);

final exportProvider = AsyncNotifierProvider<ExportNotifier, String?>(() => ExportNotifier());

class ExportNotifier extends AsyncNotifier<String?> {
  ExportTransactionsCsv get _csvUseCase => ref.read(exportCsvUseCaseProvider);
  ExportTransactionsPdf get _pdfUseCase => ref.read(exportPdfUseCaseProvider);

  TransactionState? get _transactionData => ref.read(transactionNotifierProvider).value;
  AccountState? get _accountData => ref.read(accountNotifierProvider).value;
  CategoryState? get _categoryData => ref.read(categoryNotifierProvider).value;

  List<Transaction> get _transactions => _transactionData?.transactions ?? [];
  List<Account> get _accounts => _accountData?.accounts ?? [];
  List<Category> get _categories => _categoryData?.categories ?? [];

  @override
  Future<String?> build() async => null;

  Future<void> export(ExportFormat format, {DateTime? startDate, DateTime? endDate}) async {
    state = const AsyncLoading();

    final all = _transactions;
    final filtered = (startDate == null && endDate == null)
        ? all
        : all.where((t) {
            if (startDate != null && t.date.isBefore(startDate)) return false;
            if (endDate != null && t.date.isAfter(endDate)) return false;
            return true;
          }).toList();

    final params = ExportParams(
      transactions: filtered,
      accounts: _accounts,
      categories: _categories,
      startDate: startDate,
      endDate: endDate,
    );

    final result = format == ExportFormat.csv
        ? await _csvUseCase(params)
        : await _pdfUseCase(params);

    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      AsyncData.new,
    );
  }
}
