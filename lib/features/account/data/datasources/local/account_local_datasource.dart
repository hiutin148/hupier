import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/account_model.dart';
import 'account_dao.dart';

class AccountLocalDatasource {
  final AccountDao _dao;

  AccountLocalDatasource({required AccountDao dao}) : _dao = dao;

  Future<List<AccountModel>> getAccounts() => _dao.getAccounts();

  Future<int> insertAccount(AccountModel account) => _dao.insert(account);
  Future<int> updateAccount(AccountModel account) => _dao.update(account);
  Future<int> deleteAccount(int id) => _dao.delete(id);
}

