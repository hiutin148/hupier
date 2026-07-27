import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_helper.dart';
import 'data/datasources/local/account_dao.dart';
import 'data/datasources/local/account_local_datasource.dart';
import 'data/repositories/account_repository_impl.dart';
import 'domain/repositories/account_repository.dart';

final accountDaoProvider = Provider<AccountDao>((ref) {
  return AccountDao(database: ref.read(appDatabaseProvider));
});
final accountLocalDatasourceProvider = Provider<AccountLocalDatasource>((ref) {
  return AccountLocalDatasource(dao: ref.read(accountDaoProvider));
});
final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => AccountRepositoryImpl(
    localDatasource: ref.read(accountLocalDatasourceProvider),
    database: ref.read(appDatabaseProvider),
  ),
);
