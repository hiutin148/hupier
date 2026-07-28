import 'package:flutter/material.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hupier/core/widgets/account_selector.dart';
import 'package:hupier/core/widgets/category_selector.dart';
import 'package:hupier/core/widgets/widgets.dart';
import 'package:hupier/features/account/domain/entities/account.dart';
import 'package:hupier/features/category/domain/entities/category.dart';
import 'package:hupier/features/category/domain/enums/category_type.dart';
import 'package:hupier/features/transaction/domain/entities/transaction.dart';
import 'package:hupier/features/transaction/domain/enums/transaction_type.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/extensions/string_extensions.dart';
import '../providers/transaction/transaction_provider.dart';

class AddTransactionPage extends ConsumerStatefulWidget {
  final Transaction? transaction;

  const AddTransactionPage({super.key, this.transaction});

  @override
  ConsumerState<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends ConsumerState<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();

  TransactionType _selectedType = TransactionType.expense;
  Account? _selectedAccount;
  Category? _selectedCategory;

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      _amountController.text = widget.transaction!.amount.toString();
      _noteController.text = widget.transaction!.note ?? '';
      _dateController.text = DateFormat(
        'yyyy-MM-dd',
      ).format(widget.transaction!.date);
      _selectedType = widget.transaction!.type;
      // Note: We would need to fetch account and category by ID here
      // For simplicity, we'll let the user select them again
    } else {
      // Default values for new transaction
      _dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await DatePicker.showDateTimePicker(
      context,
      showTitleActions: true,
      minTime: DateTime(1900, 1, 1),
      maxTime: DateTime(2100, 31, 12),
      currentTime: DateTime.now(),
      locale: LocaleType.vi,
    );
    if (picked != null) {
      setState(() {
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final selectedTime = _timeController.text.trim().timeFromString;

    final DateTime? picked = await DatePicker.showTimePicker(
      context,
      showTitleActions: true,
      currentTime: DateTime.now().copyWith(
        hour: selectedTime.hour,
        minute: selectedTime.minute,
      ),
      locale: LocaleType.vi,
      showSecondsColumn: false,
    );
    if (picked != null) {
      setState(() {
        _timeController.text = DateFormat('HH:mm').format(picked);
      });
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedAccount == null || _selectedCategory == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select account and category')),
        );
        return;
      }

      final transaction = Transaction(
        id: widget.transaction?.id,
        accountId: _selectedAccount!.id!,
        categoryId: _selectedCategory!.id!,
        amount: double.parse(_amountController.text.trim()),
        date: DateFormat('yyyy-MM-dd').parse(_dateController.text.trim()),
        time: _timeController.text.trim().timeFromString,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
        type: _selectedType,
      );

      try {
        if (widget.transaction == null) {
          await ref
              .read(transactionNotifierProvider.notifier)
              .createTransaction(transaction);
        } else {
          await ref
              .read(transactionNotifierProvider.notifier)
              .updateTransaction(transaction);
        }

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.transaction == null
                  ? 'Transaction created'
                  : 'Transaction updated',
            ),
          ),
        );
        context.pop();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save transaction: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.transaction == null ? 'Thêm giao dịch' : 'Sửa giao dịch',
        ),
        actions: [
          if (widget.transaction != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Xóa giao dịch'),
                    content: const Text(
                      'Bạn có chắc chắn muốn xóa giao dịch này?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Hủy'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text(
                          'Xóa',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );
                if (confirmed == true && widget.transaction != null) {
                  try {
                    await ref
                        .read(transactionNotifierProvider.notifier)
                        .deleteTransaction(widget.transaction!.id!);
                    if (!mounted) return;
                    context.pop();
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to delete: $e')),
                    );
                  }
                }
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Amount Input with Quick Buttons
              const Text(
                'Số tiền',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              AppTextField(
                controller: _amountController,
                label: 'Nhập số tiền',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập số tiền';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null || amount <= 0) {
                    return 'Vui lòng nhập số tiền hợp lệ';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              // Quick Amount Buttons
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildQuickAmountButton('50K', 50000),
                  _buildQuickAmountButton('100K', 100000),
                  _buildQuickAmountButton('200K', 200000),
                  _buildQuickAmountButton('500K', 500000),
                  _buildQuickAmountButton('1M', 1000000),
                ],
              ),
              const SizedBox(height: 24),

              // Transaction Type Toggle
              const Text(
                'Loại giao dịch',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SegmentedButton<TransactionType>(
                segments: [
                  ButtonSegment<TransactionType>(
                    value: TransactionType.expense,
                    label: Text('Chi tiêu'),
                    icon: Icon(TransactionType.expense.icon, size: 18),
                  ),
                  ButtonSegment<TransactionType>(
                    value: TransactionType.income,
                    label: Text('Thu nhập'),
                    icon: Icon(TransactionType.income.icon, size: 18),
                  ),
                ],
                selected: <TransactionType>{_selectedType},
                onSelectionChanged: (Set<TransactionType> newSelection) {
                  setState(() {
                    _selectedType = newSelection.first;
                  });
                },
              ),
              const SizedBox(height: 24),

              // Date Picker
              GestureDetector(
                onTap: () => _selectDate(context),
                child: AbsorbPointer(
                  child: AppTextField(
                    controller: _dateController,
                    label: 'Ngày tháng',
                    enabled: false,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Vui lòng chọn ngày';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () => _selectTime(context),
                child: AbsorbPointer(
                  child: AppTextField(
                    controller: _timeController,
                    label: 'Giờ (tuỳ chọn)',
                    enabled: false,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Account Selector
              AccountSelector(
                selectedAccount: _selectedAccount,
                onAccountSelected: (account) {
                  setState(() {
                    _selectedAccount = account;
                  });
                },
              ),
              const SizedBox(height: 24),

              // Category Selector
              CategorySelector(
                selectedCategory: _selectedCategory,
                filterType: _selectedType == TransactionType.expense
                    ? CategoryType.expense
                    : CategoryType.income,
                onCategorySelected: (category) {
                  setState(() {
                    _selectedCategory = category;
                  });
                },
              ),
              const SizedBox(height: 24),

              // Note
              AppTextField(
                controller: _noteController,
                label: 'Ghi chú (tùy chọn)',
                hintText: 'Ví dụ: Mua cà phê, tiền điện, lương tháng...',
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              // Submit Button
              Center(
                child: AppButton(
                  label: widget.transaction == null
                      ? 'Thêm giao dịch'
                      : 'Cập nhật giao dịch',
                  onPressed: _submit,
                  variant: AppButtonVariant.primary,
                  fullWidth: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAmountButton(String label, double amount) {
    return ElevatedButton(
      onPressed: () {
        _amountController.text = amount.toString();
      },
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      child: Text(label),
    );
  }
}
