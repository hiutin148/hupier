import 'package:hupier/features/account/domain/entities/account.dart';

abstract class AccountRepository {
  Future<List<Account>> getAccounts();

  Future<void> insertAccount(Account account);

  Future<void> updateAccount(Account account);

  Future<void> deleteAccount(int id);

  Future<double> getAccountBalance(int accountId);

  Future<double> getTotalBalance();
}

