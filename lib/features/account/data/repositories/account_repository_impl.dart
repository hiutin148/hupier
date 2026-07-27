import 'package:hupier/features/account/data/datasources/local/account_local_datasource.dart';
import 'package:hupier/features/account/data/models/account_model.dart';
import 'package:hupier/features/account/domain/entities/account.dart';
import 'package:hupier/features/account/domain/repositories/account_repository.dart';

class AccountRepositoryImpl extends AccountRepository {
  final AccountLocalDatasource _localDatasource;

  AccountRepositoryImpl({required this._localDatasource});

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
      currentBalance: account.currentBalance,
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
      currentBalance: account.currentBalance,
      createdAt: account.createdAt,
    );
    await _localDatasource.updateAccount(accountModel);
  }

  @override
  Future<void> deleteAccount(int id) async {
    await _localDatasource.deleteAccount(id);
  }
}
