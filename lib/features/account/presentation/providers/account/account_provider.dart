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

  Future<void> insertAccount(Account account) async {}
}

final accountNotifierProvider =
    AsyncNotifierProvider<AccountNotifier, AccountState>(
      () => AccountNotifier(),
    );
