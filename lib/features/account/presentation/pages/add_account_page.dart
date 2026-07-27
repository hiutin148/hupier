import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hupier/core/widgets/app_text_field.dart';
import 'package:hupier/features/account/domain/enums/account_type.dart';
import 'package:hupier/features/account/domain/entities/account.dart';
import 'package:hupier/features/account/presentation/providers/account/account_provider.dart';
import '../../../../core/widgets/custom_form_field.dart' show CustomFormField;
import 'package:go_router/go_router.dart';


class AddAccountPage extends ConsumerStatefulWidget {
  final Account? account;

  const AddAccountPage({super.key, this.account});

  @override
  ConsumerState<AddAccountPage> createState() => _AddAccountPageState();
}

class _AddAccountPageState extends ConsumerState<AddAccountPage> {
  final _formKey = GlobalKey<FormState>();
  AccountType? _selectedType;

  late final TextEditingController _nameController;
  late final TextEditingController _balanceController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _balanceController = TextEditingController();

    // If editing an account, populate the fields
    if (widget.account != null) {
      final account = widget.account!;
      _nameController.text = account.name ?? '';
      _balanceController.text = (account.initialBalance ?? 0).toString();
      _selectedType = account.type;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    if (_selectedType == null) {
      // We already have validation but double-check
      return;
    }

    final name = _nameController.text.trim();
    final balanceText = _balanceController.text.trim();

    final double initialBalance = double.tryParse(balanceText) ?? 0.0;

    if (name.isEmpty) {
      // validation should have caught this, but just in case
      return;
    }

    final account = Account(
      id: widget.account?.id, // null if creating, existing id if editing
      name: name,
      type: _selectedType!,
      initialBalance: initialBalance,
      currentBalance: initialBalance, // start with same as initial (for new) or keep existing? We'll use the entered initialBalance for currentBalance as well.
      createdAt: widget.account?.createdAt ?? DateTime.now().toIso8601String(),
    );

    // Insert or update account via the notifier
    if (widget.account == null) {
      // Creating new account
      ref.read(accountNotifierProvider.notifier).insertAccount(account);
    } else {
      // Updating existing account
      ref.read(accountNotifierProvider.notifier).updateAccount(account);
    }

    // Show success and go back
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account saved successfully')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.account != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Cập nhật ví' : 'Thêm ví')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Form(
            key: _formKey,
            child: Column(
              spacing: 6,
              children: [
                CustomFormField<AccountType>(
                  label: 'Loại ví',
                  validator: (value) =>
                  value == null ? 'Vui lòng chọn loại ví' : null,
                  onSaved: (value) => _selectedType = value,
                  builder: (state) {
                    return SizedBox(
                      height: 40,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          spacing: 8,
                          children: AccountType.values.map((type) {
                            final selected = state.value == type;
                            return OutlinedButton.icon(
                              onPressed: () => state.didChange(type),
                              icon: Icon(type.icon, size: 18),
                              label: Text(type.displayName),
                              style: OutlinedButton.styleFrom(
                                foregroundColor:
                                selected ? Colors.white : type.color,
                                backgroundColor:
                                selected ? type.color : Colors.transparent,
                                side: BorderSide(color: type.color),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  },
                ),
                AppTextField(
                  label: 'Tên ví',
                  controller: _nameController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Vui lòng nhập tên ví';
                    }
                    return null;
                  },
                ),
                AppTextField(
                  label: 'Số dư ban đầu',
                  controller: _balanceController,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Vui lòng nhập số dư ban đầu';
                    }
                    if (double.tryParse(value.trim()) == null) {
                      return 'Vui lòng nhập số hợp lệ';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _submit,
                  child: Text(isEditing ? 'Cập nhật ví' : 'Thêm ví'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}