import 'package:flutter/material.dart';
import '../core/utils/app_date_utils.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';

class ExpenseCard extends StatelessWidget {
  final TransactionModel transaction;
  final CategoryModel? category;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ExpenseCard({
    super.key,
    required this.transaction,
    this.category,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isFixed = category?.type == CategoryType.fixed;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: isFixed
              ? cs.primaryContainer
              : cs.secondaryContainer,
          child: Icon(
            isFixed ? Icons.repeat : Icons.shopping_cart_outlined,
            color: isFixed ? cs.onPrimaryContainer : cs.onSecondaryContainer,
          ),
        ),
        title: Text(
          category?.name ?? 'Sin categoría',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (transaction.notes.isNotEmpty)
              Text(transaction.notes, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              AppDateUtils.formatDate(transaction.date),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppDateUtils.formatCurrency(transaction.amount),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: cs.primary,
                  ),
            ),
            if (onEdit != null || onDelete != null)
              PopupMenuButton<String>(
                onSelected: (v) => v == 'edit' ? onEdit?.call() : onDelete?.call(),
                itemBuilder: (_) => [
                  if (onEdit != null)
                    const PopupMenuItem(value: 'edit', child: Text('Editar')),
                  if (onDelete != null)
                    const PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
