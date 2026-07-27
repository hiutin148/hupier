import 'package:hupier/features/transaction/data/models/transaction_model.dart';

abstract class TransactionLocalDataSource {
  Future<List<TransactionModel>> getTransactions();
  Future<List<TransactionModel>> getTransactionsByAccount(int accountId);
  Future<List<TransactionModel>> getTransactionsByCategory(int categoryId);
  Future<List<TransactionModel>> getTransactionsByDateRange(DateTime startDate, DateTime endDate);
  Future<TransactionModel?> getTransactionById(int id);
  Future<int> createTransaction(TransactionModel transaction);
  Future<void> updateTransaction(TransactionModel transaction);
  Future<void> deleteTransaction(int id);
  Future<double> getMonthlyIncome(int month, int year);
  Future<double> getMonthlyExpense(int month, int year);
  Future<Map<int, double>> getExpenseSummaryByCategory(int month, int year);
}