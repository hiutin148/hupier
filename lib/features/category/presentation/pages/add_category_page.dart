import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hupier/core/widgets/widgets.dart';
import 'package:hupier/features/category/domain/entities/category.dart';
import 'package:hupier/features/category/domain/enums/category_type.dart';

import '../providers/category/category_provider.dart';

class AddCategoryPage extends ConsumerStatefulWidget {
  final Category? category;

  const AddCategoryPage({super.key, this.category});

  @override
  ConsumerState<AddCategoryPage> createState() => _AddCategoryPageState();
}

class _AddCategoryPageState extends ConsumerState<AddCategoryPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _iconController = TextEditingController();
  final _colorController = TextEditingController();
  CategoryType _selectedType = CategoryType.expense;

  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      _nameController.text = widget.category!.name;
      _iconController.text = widget.category!.icon;
      _colorController.text = widget.category!.color;
      _selectedType = widget.category!.type;
    } else {
      // Default values for new category
      _iconController.text = 'category';
      _colorController.text = '#FF0000';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _iconController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      final category = Category(
        id: widget.category?.id,
        name: _nameController.text.trim(),
        type: _selectedType,
        icon: _iconController.text.trim(),
        color: _colorController.text.trim(),
      );

      try {
        if (widget.category == null) {
          await ref.read(categoryNotifierProvider.notifier).createCategory(category);
        } else {
          await ref.read(categoryNotifierProvider.notifier).updateCategory(category);
        }

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.category == null ? 'Category created' : 'Category updated')),
        );
        context.pop();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save category: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category == null ? 'Add Category' : 'Edit Category'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              AppTextField(
                controller: _nameController,
                label: 'Name',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<CategoryType>(
                initialValue: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Type',
                  border: OutlineInputBorder(),
                ),
                items: CategoryType.values.map((type) {
                  return DropdownMenuItem<CategoryType>(
                    value: type,
                    child: Text(type.displayName),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedType = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _iconController,
                label: 'Icon',
                hintText: 'e.g., restaurant, directions_car',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an icon name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _colorController,
                label: 'Color',
                hintText: 'e.g., #FF0000',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a color';
                  }
                  if (!value.startsWith('#') || value.length != 7) {
                    return 'Please enter a valid hex color (e.g., #FF0000)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              AppButton(
                label: widget.category == null ? 'Create Category' : 'Update Category',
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