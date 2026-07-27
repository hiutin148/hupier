import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hupier/features/transaction/domain/entities/transaction.dart';

part 'transaction_state.freezed.dart';

@freezed
abstract class TransactionState with _$TransactionState {
  const factory TransactionState({
    required List<Transaction> transactions,
  }) = _TransactionState;
}