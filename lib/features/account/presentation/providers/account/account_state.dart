import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hupier/features/account/domain/entities/account.dart';

part 'account_state.freezed.dart';

@Freezed(fromJson: false, toJson: false)
abstract class AccountState with _$AccountState {
  const factory AccountState({
    @Default([]) final List<Account> accounts,
  }) = _AccountState;
}