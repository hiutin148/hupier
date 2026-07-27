import 'package:hupier/features/account/domain/entities/account.dart';
import 'package:hupier/features/category/domain/entities/category.dart';
import 'package:hupier/features/transaction/domain/entities/transaction.dart';

class ExportParams {
  final List<Transaction> transactions;
  final List<Account> accounts;
  final List<Category> categories;
  final DateTime? startDate;
  final DateTime? endDate;

  const ExportParams({
    required this.transactions,
    required this.accounts,
    required this.categories,
    this.startDate,
    this.endDate,
  });
}
