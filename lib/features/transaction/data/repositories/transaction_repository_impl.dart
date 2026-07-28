import 'package:hupier/features/transaction/data/datasources/local/transaction_local_datasource.dart';
import 'package:hupier/features/transaction/data/models/transaction_model.dart';
import 'package:hupier/features/transaction/domain/entities/transaction.dart';
import 'package:hupier/features/transaction/domain/repositories/transaction_repository.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionLocalDataSource localDataSource;

  TransactionRepositoryImpl(this.localDataSource);

  @override
  Future<List<Transaction>> getTransactions() async {
    final models = await localDataSource.getTransactions();
    return models.map((model) => model.toEntity).toList()..sort((a, b) {
      final aDateTime = DateTime(
        a.date.year,
        a.date.month,
        a.date.day,
        a.time?.hour ?? 0,
        a.time?.minute ?? 0,
      );

      final bDateTime = DateTime(
        b.date.year,
        b.date.month,
        b.date.day,
        b.time?.hour ?? 0,
        b.time?.minute ?? 0,
      );

      return bDateTime.compareTo(aDateTime);
    });;
  }

  @override
  Future<List<Transaction>> getTransactionsByAccount(int accountId) async {
    final models = await localDataSource.getTransactionsByAccount(accountId);
    return models.map((model) => model.toEntity).toList();
  }

  @override
  Future<List<Transaction>> getTransactionsByCategory(int categoryId) async {
    final models = await localDataSource.getTransactionsByCategory(categoryId);
    return models.map((model) => model.toEntity).toList();
  }

  @override
  Future<List<Transaction>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final models = await localDataSource.getTransactionsByDateRange(
      startDate,
      endDate,
    );
    return models.map((model) => model.toEntity).toList();
  }

  @override
  Future<Transaction?> getTransactionById(int id) async {
    final model = await localDataSource.getTransactionById(id);
    return model?.toEntity;
  }

  @override
  Future<int> createTransaction(Transaction transaction) async {
    final model = TransactionModel(
      accountId: transaction.accountId,
      categoryId: transaction.categoryId,
      amount: transaction.amount,
      date: transaction.date,
      time: transaction.time,
      note: transaction.note,
      type: transaction.type,
    );
    return await localDataSource.createTransaction(model);
  }

  @override
  Future<void> updateTransaction(Transaction transaction) async {
    final model = TransactionModel(
      id: transaction.id,
      accountId: transaction.accountId,
      categoryId: transaction.categoryId,
      amount: transaction.amount,
      date: transaction.date,
      time: transaction.time,
      note: transaction.note,
      type: transaction.type,
    );
    await localDataSource.updateTransaction(model);
  }

  @override
  Future<void> deleteTransaction(int id) async {
    await localDataSource.deleteTransaction(id);
  }

  @override
  Future<double> getMonthlyIncome(int month, int year) async {
    return await localDataSource.getMonthlyIncome(month, year);
  }

  @override
  Future<double> getMonthlyExpense(int month, int year) async {
    return await localDataSource.getMonthlyExpense(month, year);
  }

  @override
  Future<Map<int, double>> getExpenseSummaryByCategory(
    int month,
    int year,
  ) async {
    return await localDataSource.getExpenseSummaryByCategory(month, year);
  }
}
