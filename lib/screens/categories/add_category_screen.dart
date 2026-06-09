import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../models/category_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';

class AddCategoryScreen extends ConsumerStatefulWidget {
  final String? categoryId;

  const AddCategoryScreen({super.key, this.categoryId});

  @override
  ConsumerState<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends ConsumerState<AddCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  CategoryType _type = CategoryType.variable;
  bool _loading = false;
  bool _initialized = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _initFromExisting(List<CategoryModel> cats) {
    if (_initialized || widget.categoryId == null) return;
    try {
      final cat = cats.firstWhere((c) => c.id == widget.categoryId);
      _nameCtrl.text = cat.name;
      _type = cat.type;
      _initialized = true;
    } catch (_) {}
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final uid = ref.read(authStateProvider).valueOrNull!.uid;
    final repo = ref.read(categoryRepositoryProvider(uid));

    try {
      final cat = CategoryModel(
        id: widget.categoryId ?? const Uuid().v4(),
        name: _nameCtrl.text.trim(),
        type: _type,
        createdAt: DateTime.now(),
      );

      if (widget.categoryId != null) {
        await repo.update(cat);
      } else {
        await repo.add(cat);
      }

      if (mounted) context.go('/categories');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(authStateProvider).valueOrNull?.uid;
    if (uid == null) return const SizedBox.shrink();

    ref.watch(categoriesProvider(uid)).whenData(_initFromExisting);

    final isEdit = widget.categoryId != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Editar categoría' : 'Nueva categoría')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre de la categoría',
                prefixIcon: Icon(Icons.label_outline),
                border: OutlineInputBorder(),
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'Ingresa el nombre' : null,
            ),
            const SizedBox(height: 24),
            Text('Tipo', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<CategoryType>(
              segments: const [
                ButtonSegment(
                  value: CategoryType.fixed,
                  label: Text('Fijo'),
                  icon: Icon(Icons.repeat),
                ),
                ButtonSegment(
                  value: CategoryType.variable,
                  label: Text('Variable'),
                  icon: Icon(Icons.shopping_cart_outlined),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 8),
            Text(
              _type == CategoryType.fixed
                  ? 'Gastos que se repiten cada mes con el mismo monto (arriendo, servicios, suscripciones).'
                  : 'Gastos que varían en monto o frecuencia (comida, ropa, ocio).',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(isEdit ? 'Guardar cambios' : 'Crear categoría'),
            ),
          ],
        ),
      ),
    );
  }
}
