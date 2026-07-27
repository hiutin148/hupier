import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hupier/core/widgets/widgets.dart';
import 'package:hupier/features/category/domain/entities/category.dart';
import 'package:hupier/router/app_router.dart';

import '../providers/category/category_provider.dart';

class CategoryPage extends ConsumerWidget {
  const CategoryPage({super.key});

  void _goToAdd(BuildContext context) {
    context.go(AppRouter.addCategory);
  }

  void _goToEdit(BuildContext context, Category category) {
    context.go('${AppRouter.category}/${AppRouter.add}', extra: category);
  }

  Future<void> _deleteCategory(BuildContext context, WidgetRef ref, int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: const Text('Are you sure you want to delete this category?'),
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
        await ref.read(categoryNotifierProvider.notifier).deleteCategory(id);
        // Optionally show a snackbar
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Category deleted')),
        );
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete category: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(categoryNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: state.when(
        data: (data) {
          return CustomScrollView(
            slivers: [
              SliverList.builder(
                itemCount: data.categories.length,
                itemBuilder: (context, index) {
                  final category = data.categories[index];
                  return ListTile(
                    leading: Icon(
                      _getIconData(category.icon),
                      color: _parseColor(category.color),
                    ),
                    title: Text(category.name),
                    subtitle: Text(category.type.displayName),
                    onTap: () => _goToEdit(context, category),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteCategory(context, ref, category.id!),
                    ),
                  );
                },
              ),
              SliverToBoxAdapter(
                child: AppButton(
                  label: 'Add Category',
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

  IconData _getIconData(String iconName) {
    // Map icon names to Material Icons
    switch (iconName) {
      case 'restaurant': return Icons.restaurant;
      case 'directions_car': return Icons.directions_car;
      case 'shopping_bag': return Icons.shopping_bag;
      case 'receipt': return Icons.receipt;
      case 'movie': return Icons.movie;
      case 'local_hospital': return Icons.local_hospital;
      case 'work': return Icons.work;
      case 'card_giftcard': return Icons.card_giftcard;
      default: return Icons.category;
    }
  }

  Color _parseColor(String colorString) {
    try {
      if (colorString.startsWith('#')) {
        return Color(int.parse(colorString.substring(1), radix: 16) + 0xFF000000);
      }
      return Colors.grey;
    } catch (e) {
      return Colors.grey;
    }
  }
}