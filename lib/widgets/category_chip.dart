import 'package:flutter/material.dart';
import '../models/category_model.dart';

class CategoryChip extends StatelessWidget {
  final CategoryModel category;
  final bool selected;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    required this.category,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(category.name),
      selected: selected,
      onSelected: (_) => onTap(),
      avatar: Icon(
        category.type == CategoryType.fixed ? Icons.repeat : Icons.shopping_cart_outlined,
        size: 16,
      ),
    );
  }
}
