import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/category_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  CategoryType? _filterType;

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(authStateProvider).valueOrNull?.uid;
    if (uid == null) return const SizedBox.shrink();

    final catAsync = ref.watch(categoriesProvider(uid));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categorías'),
        leading: BackButton(onPressed: () => context.go('/')),
        actions: [
          SegmentedButton<CategoryType?>(
            segments: const [
              ButtonSegment(value: null, icon: Icon(Icons.all_inclusive, size: 18)),
              ButtonSegment(value: CategoryType.fixed, label: Text('Fijos')),
              ButtonSegment(value: CategoryType.variable, label: Text('Var.')),
            ],
            selected: {_filterType},
            onSelectionChanged: (s) => setState(() => _filterType = s.first),
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/categories/add'),
        child: const Icon(Icons.add),
      ),
      body: catAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (cats) {
          final filtered = _filterType == null
              ? cats
              : cats.where((c) => c.type == _filterType).toList();

          if (filtered.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.category_outlined, size: 48),
                  SizedBox(height: 12),
                  Text('Sin categorías'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 80, top: 8),
            itemCount: filtered.length,
            itemBuilder: (_, i) {
              final cat = filtered[i];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: cat.type == CategoryType.fixed
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Theme.of(context).colorScheme.secondaryContainer,
                    child: Icon(
                      cat.type == CategoryType.fixed ? Icons.repeat : Icons.shopping_cart_outlined,
                      size: 18,
                    ),
                  ),
                  title: Text(cat.name),
                  subtitle: Text(cat.type.label),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => context.go('/categories/edit/${cat.id}'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _confirmDelete(context, uid, cat.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, String uid, String catId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar categoría'),
        content: const Text('¿Seguro que quieres eliminar esta categoría?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref.read(categoryRepositoryProvider(uid)).delete(catId);
    }
  }
}
