import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hupier/core/widgets/widgets.dart';
import 'package:hupier/features/transaction/domain/entities/transaction.dart';
import 'package:hupier/router/app_router.dart';

import '../providers/transaction/transaction_provider.dart';

class TransactionPage extends ConsumerWidget {
  const TransactionPage({super.key});

  void _goToAdd(BuildContext context) {
    context.go(AppRouter.addTransaction);
  }

  void _goToEdit(BuildContext context, Transaction transaction) {
    context.go('${AppRouter.transaction}/${AppRouter.add}', extra: transaction);
  }

  Future<void> _deleteTransaction(BuildContext context, WidgetRef ref, int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text('Are you sure you want to delete this transaction?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ?? false;

    if (confirmed) {
      // Check if the widget is still mounted after the async gap
      if (!context.mounted) return;
      try {
        await ref.read(transactionNotifierProvider.notifier).deleteTransaction(id);
        // Optionally show a snackbar
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaction deleted')),
        );
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete transaction: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(transactionNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: state.when(
        data: (data) {
          return CustomScrollView(
            slivers: [
              SliverList.builder(
                itemCount: data.transactions.length,
                itemBuilder: (context, index) {
                  final transaction = data.transactions[index];
                  return ListTile(
                    title: Text('${transaction.type.name}: ${transaction.amount}'),
                    subtitle: Text(transaction.date.toString()),
                    onTap: () => _goToEdit(context, transaction),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteTransaction(context, ref, transaction.id!),
                    ),
                  );
                },
              ),
              SliverToBoxAdapter(
                child: AppButton(
                  label: 'Add Transaction',
                  onPressed: () => _goToAdd(context),
                  variant: AppButtonVariant.outline,
                ),
              ),
            ],
          );
        },
        error: (error, stackTrace) {
          return Center(child: Text('Error: $error'));
        },
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}