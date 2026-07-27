import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hupier/core/widgets/widgets.dart';
import 'package:hupier/features/account/domain/entities/account.dart';
import 'package:hupier/router/app_router.dart';

import '../providers/account/account_provider.dart';

class AccountPage extends ConsumerWidget {
  const AccountPage({super.key});

  void _goToAdd(BuildContext context) {
    context.go(AppRouter.addAccount);
  }

  void _goToEdit(BuildContext context, Account account) {
    context.go('${AppRouter.account}/${AppRouter.add}', extra: account);
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref, int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text('Are you sure you want to delete this account?'),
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
        await ref.read(accountNotifierProvider.notifier).deleteAccount(id);
        // Optionally show a snackbar
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account deleted')),
        );
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete account: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(accountNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Accounts')),
      body: state.when(
        data: (data) {
          return CustomScrollView(
            slivers: [
              SliverList.builder(
                itemCount: data.accounts.length,
                itemBuilder: (context, index) {
                  final account = data.accounts[index];
                  return ListTile(
                    title: Text(account.name ?? ''),
                    onTap: () => _goToEdit(context, account),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteAccount(context, ref, account.id!),
                    ),
                  );
                },
              ),
              SliverToBoxAdapter(
                child: AppButton(
                  label: 'Thêm ví',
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