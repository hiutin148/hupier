import 'package:hupier/features/transaction/domain/entities/transaction.dart';

abstract class TransactionRepository {
  Future<List<Transaction>> getTransactions();
  Future<List<Transaction>> getTransactionsByAccount(int accountId);
  Future<List<Transaction>> getTransactionsByCategory(int categoryId);
  Future<List<Transaction>> getTransactionsByDateRange(DateTime startDate, DateTime endDate);
  Future<Transaction?> getTransactionById(int id);
  Future<int> createTransaction(Transaction transaction);
  Future<void> updateTransaction(Transaction transaction);
  Future<void> deleteTransaction(int id);
  Future<double> getMonthlyIncome(int month, int year);
  Future<double> getMonthlyExpense(int month, int year);
  Future<Map<int, double>> getExpenseSummaryByCategory(int month, int year);
}