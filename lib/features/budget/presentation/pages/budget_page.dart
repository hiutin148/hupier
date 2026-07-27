import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hupier/core/widgets/widgets.dart';
import 'package:hupier/features/budget/domain/entities/budget.dart';
import 'package:hupier/router/app_router.dart';
import 'package:intl/intl.dart';

import '../providers/budget/budget_provider.dart';

class BudgetPage extends ConsumerWidget {
  const BudgetPage({super.key});


  void _goToEdit(BuildContext context, Budget budget) {
    context.go('${AppRouter.budget}/${AppRouter.add}', extra: budget);
  }

  Future<void> _deleteBudget(BuildContext context, WidgetRef ref, int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Budget'),
        content: const Text('Are you sure you want to delete this budget?'),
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
        await ref.read(budgetNotifierProvider.notifier).deleteBudget(id);
        // Optionally show a snackbar
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Budget deleted')),
        );
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete budget: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(budgetNotifierProvider);
    final currentMonth = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ngân sách'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Hướng dẫn ngân sách'),
                  content: const Text(
                    '• Xanh: Bình thường (dưới 80% hạn mức)\n'
                    '• Cam: Gần hạn mức (80-100%)\n'
                    '• Đỏ: Đã vượt hạn mức (trên 100%)',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Đóng'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: state.when(
        data: (data) {
          // Filter budgets for current month
          final currentMonthBudgets = data.budgets.where((budget) {
            return budget.month.year == currentMonth.year &&
                   budget.month.month == currentMonth.month;
          }).toList();

          return Column(
            children: [
              // Monthly Summary
              Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        'Ngân sách tháng ${DateFormat('MM/yyyy').format(currentMonth)}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${currentMonthBudgets.length} danh mục có ngân sách',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),

              // Budget List with Progress Bars
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: currentMonthBudgets.length,
                  itemBuilder: (context, index) {
                    final budget = currentMonthBudgets[index];

                    // Calculate progress (placeholder - in real app, fetch from transactions)
                    final spentAmount = 0.0; // Would come from transaction repository
                    final progress = spentAmount / budget.limitAmount;
                    final remaining = budget.limitAmount - spentAmount;

                    // Determine status and color
                    final status = progress >= 1.0
                        ? 'Vượt hạn mức'
                        : progress >= 0.8
                            ? 'Gần hạn mức'
                            : 'Bình thường';

                    final progressColor = progress >= 1.0
                        ? Colors.red
                        : progress >= 0.8
                            ? Colors.orange
                            : Colors.green;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Danh mục #${budget.categoryId}',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                PopupMenuButton<String>(
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Sửa ngân sách'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Xóa ngân sách'),
                                    ),
                                  ],
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _goToEdit(context, budget);
                                    } else if (value == 'delete') {
                                      _deleteBudget(context, ref, budget.id!);
                                    }
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Hạn mức: ${NumberFormat.currency(symbol: '₫').format(budget.limitAmount)}',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Đã dùng: ${NumberFormat.currency(symbol: '₫').format(spentAmount)}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              'Còn lại: ${NumberFormat.currency(symbol: '₫').format(remaining)}',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: progressColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            LinearProgressIndicator(
                              value: progress > 1.0 ? 1.0 : progress,
                              backgroundColor: Colors.grey[200],
                              color: progressColor,
                              minHeight: 8,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Chip(
                                  label: Text(status),
                                  backgroundColor: progressColor.withOpacity(0.2),
                                  labelStyle: TextStyle(color: progressColor),
                                ),
                                Text('${(progress * 100).toStringAsFixed(1)}%'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Add Budget Button
              Padding(
                padding: const EdgeInsets.all(16),
                child: AppButton(
                  label: 'Thêm ngân sách',
                  onPressed: () => context.go(AppRouter.addBudget),
                  variant: AppButtonVariant.primary,
                  fullWidth: true,
                ),
              ),
            ],
          );
        },
        error: (error, stackTrace) {
          return Center(child: Text('Lỗi: $error'));
        },
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}