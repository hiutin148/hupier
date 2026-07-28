import 'package:flutter/material.dart';
import 'package:hupier/features/transaction/domain/enums/transaction_type.dart';

class Transaction {
  final int? id;
  final int accountId;
  final int categoryId;
  final double amount;
  final DateTime date;
  final TimeOfDay? time;
  final String? note;
  final TransactionType type;

  Transaction({
    this.id,
    required this.accountId,
    required this.categoryId,
    required this.amount,
    required this.date,
    required this.time,
    this.note,
    required this.type,
  });
}