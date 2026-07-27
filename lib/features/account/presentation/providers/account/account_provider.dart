import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hupier/features/account/domain/entities/account.dart';

import '../../../providers.dart';
import 'account_state.dart';

class AccountNotifier extends AsyncNotifier<AccountState> {
  @override
  FutureOr<AccountState> build() async {
    final accounts = await ref.read(accountRepositoryProvider).getAccounts();
    return AccountState(accounts: accounts);
  }

  Future<void> insertAccount(Account account) async {
    await ref.read(accountRepositoryProvider).insertAccount(account);
    // Refresh the state by refetching accounts
    final accounts = await ref.read(accountRepositoryProvider).getAccounts();
    state = AsyncData(AccountState(accounts: accounts));
  }

  Future<void> updateAccount(Account account) async {
    await ref.read(accountRepositoryProvider).updateAccount(account);
    // Refresh the state by refetching accounts
    final accounts = await ref.read(accountRepositoryProvider).getAccounts();
    state = AsyncData(AccountState(accounts: accounts));
  }

  Future<void> deleteAccount(int id) async {
    await ref.read(accountRepositoryProvider).deleteAccount(id);
    // Refresh the state by refetching accounts
    final accounts = await ref.read(accountRepositoryProvider).getAccounts();
    state = AsyncData(AccountState(accounts: accounts));
  }
}

final accountNotifierProvider =
    AsyncNotifierProvider<AccountNotifier, AccountState>(
      () => AccountNotifier(),
    );
