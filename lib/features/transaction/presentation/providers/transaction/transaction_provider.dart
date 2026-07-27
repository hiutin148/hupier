import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hupier/core/database/database_helper.dart';
import 'package:hupier/features/transaction/data/datasources/local/transaction_local_datasource_impl.dart';
import 'package:hupier/features/transaction/data/repositories/transaction_repository_impl.dart';
import 'package:hupier/features/transaction/domain/entities/transaction.dart';
import 'package:hupier/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:hupier/features/transaction/domain/usecases/create_transaction.dart';
import 'package:hupier/features/transaction/domain/usecases/delete_transaction.dart';
import 'package:hupier/features/transaction/domain/usecases/get_transaction_by_id.dart';
import 'package:hupier/features/transaction/domain/usecases/get_transactions.dart';
import 'package:hupier/features/transaction/domain/usecases/update_transaction.dart';
import 'package:hupier/features/transaction/domain/usecases/get_monthly_income.dart';
import 'package:hupier/features/transaction/domain/usecases/get_monthly_expense.dart';
import 'package:hupier/features/transaction/domain/usecases/get_expense_summary_by_category.dart';

import 'transaction_state.dart';

class TransactionNotifier extends AsyncNotifier<TransactionState> {
  @override
  FutureOr<TransactionState> build() async {
    final result = await ref.read(getTransactionsProvider).call(null);
    return result.fold(
      (failure) => throw Exception(failure.message),
      (transactions) => TransactionState(transactions: transactions),
    );
  }

  Future<void> createTransaction(Transaction transaction) async {
    final result = await ref.read(createTransactionProvider).call(transaction);
    result.fold(
      (failure) => throw Exception(failure.message),
      (id) async {
        // Refresh the state by refetching transactions
        final transactionsResult = await ref.read(getTransactionsProvider).call(null);
        transactionsResult.fold(
          (failure) => throw Exception(failure.message),
          (transactions) => state = AsyncData(TransactionState(transactions: transactions)),
        );
      },
    );
  }

  Future<void> updateTransaction(Transaction transaction) async {
    final result = await ref.read(updateTransactionProvider).call(transaction);
    result.fold(
      (failure) => throw Exception(failure.message),
      (_) async {
        // Refresh the state by refetching transactions
        final transactionsResult = await ref.read(getTransactionsProvider).call(null);
        transactionsResult.fold(
          (failure) => throw Exception(failure.message),
          (transactions) => state = AsyncData(TransactionState(transactions: transactions)),
        );
      },
    );
  }

  Future<void> deleteTransaction(int id) async {
    final result = await ref.read(deleteTransactionProvider).call(id);
    result.fold(
      (failure) => throw Exception(failure.message),
      (_) async {
        // Refresh the state by refetching transactions
        final transactionsResult = await ref.read(getTransactionsProvider).call(null);
        transactionsResult.fold(
          (failure) => throw Exception(failure.message),
          (transactions) => state = AsyncData(TransactionState(transactions: transactions)),
        );
      },
    );
  }
}

final transactionNotifierProvider =
    AsyncNotifierProvider<TransactionNotifier, TransactionState>(
      () => TransactionNotifier(),
    );

// Use case providers
final getTransactionsProvider = Provider<GetTransactions>((ref) {
  return GetTransactions(ref.read(transactionRepositoryProvider));
});

final getTransactionByIdProvider = Provider<GetTransactionById>((ref) {
  return GetTransactionById(ref.read(transactionRepositoryProvider));
});

final createTransactionProvider = Provider<CreateTransaction>((ref) {
  return CreateTransaction(ref.read(transactionRepositoryProvider));
});

final updateTransactionProvider = Provider<UpdateTransaction>((ref) {
  return UpdateTransaction(ref.read(transactionRepositoryProvider));
});

final deleteTransactionProvider = Provider<DeleteTransaction>((ref) {
  return DeleteTransaction(ref.read(transactionRepositoryProvider));
});

// Dashboard use case providers
final getMonthlyIncomeProvider = Provider<GetMonthlyIncome>((ref) {
  return GetMonthlyIncome(ref.read(transactionRepositoryProvider));
});

final getMonthlyExpenseProvider = Provider<GetMonthlyExpense>((ref) {
  return GetMonthlyExpense(ref.read(transactionRepositoryProvider));
});

final getExpenseSummaryByCategoryProvider = Provider<GetExpenseSummaryByCategory>((ref) {
  return GetExpenseSummaryByCategory(ref.read(transactionRepositoryProvider));
});

// Repository provider
final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepositoryImpl(
    TransactionLocalDataSourceImpl(ref.read(appDatabaseProvider)),
  );
});