import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hupier/features/account/domain/entities/account.dart';

import '../../data/datasources/local/account_local_datasource.dart';
import '../../data/repositories/account_repository_impl.dart';

abstract class AccountRepository {
  Future<List<Account>> getAccounts();

  Future<void> insertAccount(Account account);

  Future<void> updateAccount(Account account);

  Future<void> deleteAccount(int id);
}

