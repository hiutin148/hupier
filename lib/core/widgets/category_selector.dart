import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hupier/features/category/domain/entities/category.dart';
import 'package:hupier/features/category/domain/enums/category_type.dart';
import 'package:hupier/features/category/presentation/providers/category/category_provider.dart';

class CategorySelector extends ConsumerStatefulWidget {
  final Category? selectedCategory;
  final CategoryType? filterType; // Only show income or expense categories
  final ValueChanged<Category?> onCategorySelected;

  const CategorySelector({
    super.key,
    required this.selectedCategory,
    this.filterType,
    required this.onCategorySelected,
  });

  @override
  ConsumerState<CategorySelector> createState() => _CategorySelectorState();
}

class _CategorySelectorState extends ConsumerState<CategorySelector> {
  @override
  Widget build(BuildContext context) {
    final categoriesState = ref.watch(categoryNotifierProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Chọn danh mục', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        categoriesState.when(
          data: (data) {
            final filteredCategories = widget.filterType != null
                ? data.categories.where((cat) => cat.type == widget.filterType).toList()
                : data.categories;

            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: filteredCategories.map((category) {
                final isSelected = widget.selectedCategory?.id == category.id;
                return ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_getIconData(category.icon), size: 18),
                      const SizedBox(width: 4),
                      Text(category.name),
                    ],
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      widget.onCategorySelected(category);
                    } else {
                      widget.onCategorySelected(null);
                    }
                  },
                  backgroundColor: Colors.grey[200],
                  selectedColor: _parseColor(category.color),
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
      return Theme.of(context).colorScheme.primary;
    } catch (e) {
      return Theme.of(context).colorScheme.primary;
    }
  }
}