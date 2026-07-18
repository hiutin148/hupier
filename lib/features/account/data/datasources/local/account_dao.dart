import 'package:hupier/core/database/database_helper.dart';
import 'package:hupier/features/account/data/datasources/local/account_table.dart';

import '../../models/account_model.dart';

class AccountDao {
  final AppDatabase _database;

  AccountDao({required AppDatabase database}) : _database = database;

  Future<List<AccountModel>> getAccounts() async {
    final db = await _database.database;
    return db.query(AccountTable.table).then((value) {
      return value.map(AccountModel.fromJson).toList();
    });
  }

  Future<int> insert(AccountModel account) async {
    final db = await _database.database;
    return db.insert(AccountTable.table, account.toJson());
  }
}
