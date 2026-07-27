import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:hupier/core/error/failures.dart';
import 'package:hupier/features/account/providers.dart';
import 'package:hupier/router/app_router.dart';
import 'package:hupier/features/category/domain/entities/category.dart';
import 'package:hupier/features/category/domain/enums/category_type.dart';
import 'package:hupier/features/category/presentation/providers/category/category_provider.dart';
import 'package:hupier/features/transaction/domain/enums/transaction_type.dart';
import 'package:hupier/features/transaction/presentation/providers/transaction/transaction_provider.dart';
import 'package:intl/intl.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMonth = DateTime.now();
    final monthName = DateFormat('MMMM yyyy').format(currentMonth);

    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard - $monthName'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            tooltip: 'Xuất báo cáo',
            onPressed: () => context.push(AppRouter.exportReport),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Section
              const Text('Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildSummarySection(ref, currentMonth.month, currentMonth.year),
              const SizedBox(height: 24),

              // Expense Chart Section
              const Text('Expense by Category', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildExpenseChartSection(ref, currentMonth.month, currentMonth.year),
              const SizedBox(height: 24),

              // Recent Transactions Section
              const Text('Recent Transactions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildRecentTransactionsSection(ref),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummarySection(WidgetRef ref, int month, int year) {
    final incomeFuture = ref.watch(getMonthlyIncomeProvider).call((month, year));
    final expenseFuture = ref.watch(getMonthlyExpenseProvider).call((month, year));
    final totalBalanceFuture = ref.watch(accountRepositoryProvider).getTotalBalance();

    return FutureBuilder(
      future: Future.wait<dynamic>([incomeFuture, expenseFuture]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final incomeResult = snapshot.data![0] as Either<Failure, double>;
        final expenseResult = snapshot.data![1] as Either<Failure, double>;

        return FutureBuilder<double>(
          future: totalBalanceFuture,
          builder: (context, balanceSnapshot) {
            if (balanceSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (balanceSnapshot.hasError) {
              return Center(child: Text('Error: ${balanceSnapshot.error}'));
            }

            final income = incomeResult.fold((l) => 0.0, (r) => r);
            final expense = expenseResult.fold((l) => 0.0, (r) => r);
            final totalBalance = balanceSnapshot.data ?? 0.0;

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildSummaryItem('Total Income', income, Colors.green),
                    const SizedBox(height: 8),
                    _buildSummaryItem('Total Expense', expense, Colors.red),
                    const SizedBox(height: 8),
                    _buildSummaryItem('Total Balance', totalBalance, Colors.blue),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSummaryItem(String label, double amount, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 16)),
        Text(
          NumberFormat.currency(symbol: '₫').format(amount),
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  Widget _buildExpenseChartSection(WidgetRef ref, int month, int year) {
    final expenseSummaryFuture = ref.watch(getExpenseSummaryByCategoryProvider).call((month, year));
    final categoriesFuture = ref.watch(getCategoriesProvider).call(null);

    return FutureBuilder(
      future: Future.wait([expenseSummaryFuture, categoriesFuture]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final expenseSummaryResult = snapshot.data![0] as Either<Failure, Map<int, double>>;
        final categoriesResult = snapshot.data![1] as Either<Failure, List<Category>>;

        final expenseSummary = expenseSummaryResult.fold((l) => <int, double>{}, (r) => r);
        final categories = categoriesResult.fold((l) => <Category>[], (r) => r);

        if (expenseSummary.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: Text('No expense data for this month')),
            ),
          );
        }

        // Prepare data for pie chart
        final chartData = expenseSummary.entries.map((entry) {
          final category = categories.firstWhere(
            (cat) => cat.id == entry.key,
            orElse: () => Category(id: entry.key, name: 'Unknown', type: CategoryType.expense, icon: 'category', color: '#FF0000'),
          );
          return {
            'category': category,
            'amount': entry.value,
          };
        }).toList();

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              height: 300,
              child: PieChart(
                PieChartData(
                  sections: chartData.map((data) {
                    final category = data['category'] as Category;
                    final amount = data['amount'] as double;
                    return PieChartSectionData(
                      value: amount,
                      title: category.name,
                      color: _parseColor(category.color),
                      radius: 100,
                      titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                    );
                  }).toList(),
                  sectionsSpace: 2,
                  centerSpaceRadius: 50,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _parseColor(String colorString) {
    try {
      if (colorString.startsWith('#')) {
        return Color(int.parse(colorString.substring(1), radix: 16) + 0xFF000000);
      }
      return Colors.grey;
    } catch (e) {
      return Colors.grey;
    }
  }

  Widget _buildRecentTransactionsSection(WidgetRef ref) {
    final transactionsState = ref.watch(transactionNotifierProvider);

    return transactionsState.when(
      data: (data) {
        final recentTransactions = data.transactions.take(5).toList();

        if (recentTransactions.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: Text('No recent transactions')),
            ),
          );
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: recentTransactions.map((transaction) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    children: [
                      Icon(
                        transaction.type == TransactionType.income ? Icons.arrow_downward : Icons.arrow_upward,
                        color: transaction.type == TransactionType.income ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              transaction.type.name,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              DateFormat('yyyy-MM-dd').format(transaction.date),
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        NumberFormat.currency(symbol: '₫').format(transaction.amount),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: transaction.type == TransactionType.income ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
      error: (error, stackTrace) {
        return Center(child: Text('Error: $error'));
      },
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }
}