import 'package:hupier/core/database/database_helper.dart';
import 'package:hupier/features/account/data/datasources/local/account_local_datasource.dart';
import 'package:hupier/features/account/data/models/account_model.dart';
import 'package:hupier/features/account/domain/entities/account.dart';
import 'package:hupier/features/account/domain/repositories/account_repository.dart';

class AccountRepositoryImpl implements AccountRepository {
  final AccountLocalDatasource _localDatasource;
  final AppDatabase _database;

  AccountRepositoryImpl({required this._localDatasource, required this._database});

  @override
  Future<List<Account>> getAccounts() {
    return _localDatasource.getAccounts().then((value) {
      return value.map((e) => e.toEntity).toList();
    });
  }

  @override
  Future<void> insertAccount(Account account) async {
    final accountModel = AccountModel(
      id: null,
      name: account.name,
      type: account.type,
      initialBalance: account.initialBalance,
      createdAt: account.createdAt,
    );
    await _localDatasource.insertAccount(accountModel);
  }

  @override
  Future<void> updateAccount(Account account) async {
    if (account.id == null) {
      throw Exception('Cannot update account without ID');
    }

    final accountModel = AccountModel(
      id: account.id,
      name: account.name,
      type: account.type,
      initialBalance: account.initialBalance,
      createdAt: account.createdAt,
    );
    await _localDatasource.updateAccount(accountModel);
  }

  @override
  Future<void> deleteAccount(int id) async {
    await _localDatasource.deleteAccount(id);
  }

  @override
  Future<double> getAccountBalance(int accountId) async {
    return await _database.getAccountBalance(accountId);
  }

  @override
  Future<double> getTotalBalance() async {
    return await _database.getTotalBalance();
  }
}
