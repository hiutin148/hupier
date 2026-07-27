import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hupier/features/account/domain/entities/account.dart';
import 'package:hupier/features/account/presentation/providers/account/account_provider.dart';

class AccountSelector extends ConsumerStatefulWidget {
  final Account? selectedAccount;
  final ValueChanged<Account?> onAccountSelected;

  const AccountSelector({
    super.key,
    required this.selectedAccount,
    required this.onAccountSelected,
  });

  @override
  ConsumerState<AccountSelector> createState() => _AccountSelectorState();
}

class _AccountSelectorState extends ConsumerState<AccountSelector> {
  @override
  Widget build(BuildContext context) {
    final accountsState = ref.watch(accountNotifierProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Chọn ví', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        accountsState.when(
          data: (data) {
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: data.accounts.map((account) {
                final isSelected = widget.selectedAccount?.id == account.id;
                return ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(account.type?.icon ?? Icons.account_balance_wallet, size: 18),
                      const SizedBox(width: 4),
                      Text(account.name ?? ''),
                    ],
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      widget.onAccountSelected(account);
                    } else {
                      widget.onAccountSelected(null);
                    }
                  },
                  avatar: account.type != null
                      ? Icon(account.type!.icon, color: account.type!.color)
                      : null,
                  backgroundColor: Colors.grey[200],
                  selectedColor: Theme.of(context).colorScheme.primary,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                  ),
                );
              }).toList(),
            );
          },
          loading: () => const CircularProgressIndicator(),
          error: (error, stack) => Text('Error: $error'),
        ),
      ],
    );
  }
}