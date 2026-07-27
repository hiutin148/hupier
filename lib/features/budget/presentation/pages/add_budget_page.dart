import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hupier/core/widgets/widgets.dart';
import 'package:hupier/features/budget/domain/entities/budget.dart';
import 'package:hupier/features/category/domain/entities/category.dart';
import 'package:intl/intl.dart';

import '../providers/budget/budget_provider.dart';

class AddBudgetPage extends ConsumerStatefulWidget {
  final Budget? budget;

  const AddBudgetPage({super.key, this.budget});

  @override
  ConsumerState<AddBudgetPage> createState() => _AddBudgetPageState();
}

class _AddBudgetPageState extends ConsumerState<AddBudgetPage> {
  final _formKey = GlobalKey<FormState>();
  final _limitAmountController = TextEditingController();
  final _monthController = TextEditingController();

  Category? _selectedCategory;

  @override
  void initState() {
    super.initState();
    if (widget.budget != null) {
      _limitAmountController.text = widget.budget!.limitAmount.toString();
      _monthController.text = DateFormat('yyyy-MM').format(widget.budget!.month);
      // Note: We would need to fetch category by ID here
      // For simplicity, we'll let the user select it again
    } else {
      // Default values for new budget
      _monthController.text = DateFormat('yyyy-MM').format(DateTime.now());
    }
  }

  @override
  void dispose() {
    _limitAmountController.dispose();
    _monthController.dispose();
    super.dispose();
  }

  Future<void> _selectMonth(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(DateTime.now().year, DateTime.now().month, 1),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        _monthController.text = DateFormat('yyyy-MM').format(picked);
      });
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedCategory == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a category')),
        );
        return;
      }

      final monthParts = _monthController.text.split('-');
      final year = int.parse(monthParts[0]);
      final month = int.parse(monthParts[1]);

      final budget = Budget(
        id: widget.budget?.id,
        categoryId: _selectedCategory!.id!,
        month: DateTime(year, month),
        limitAmount: double.parse(_limitAmountController.text.trim()),
      );

      try {
        if (widget.budget == null) {
          await ref.read(budgetNotifierProvider.notifier).createBudget(budget);
        } else {
          await ref.read(budgetNotifierProvider.notifier).updateBudget(budget);
        }

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.budget == null ? 'Budget created' : 'Budget updated')),
        );
        context.pop();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save budget: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.budget == null ? 'Add Budget' : 'Edit Budget'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              AppTextField(
                controller: _limitAmountController,
                label: 'Limit Amount',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a limit amount';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null || amount <= 0) {
                    return 'Please enter a valid positive amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => _selectMonth(context),
                child: AbsorbPointer(
                  child: AppTextField(
                    controller: _monthController,
                    label: 'Month',
                    enabled: false,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select a month';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Category selector would go here
              const SizedBox(height: 24),
              AppButton(
                label: widget.budget == null ? 'Create Budget' : 'Update Budget',
                onPressed: _submit,
                variant: AppButtonVariant.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}