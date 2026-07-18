import 'package:hupier/features/account/data/datasources/local/account_local_datasource.dart';
import 'package:hupier/features/account/data/models/account_model.dart';
import 'package:hupier/features/account/domain/entities/account.dart';
import 'package:hupier/features/account/domain/repositories/account_repository.dart';

class AccountRepositoryImpl extends AccountRepository {
  final AccountLocalDatasource _localDatasource;

  AccountRepositoryImpl({required AccountLocalDatasource localDatasource})
    : _localDatasource = localDatasource;

  @override
  Future<List<Account>> getAccounts() {
    return _localDatasource.getAccounts().then((value) {
      return value.map((e) => e.toEntity).toList();
    });
  }
}
