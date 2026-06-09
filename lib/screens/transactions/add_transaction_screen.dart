import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../models/transaction_model.dart';
import '../../core/utils/app_date_utils.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/transaction_provider.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  final String? transactionId;

  const AddTransactionScreen({super.key, this.transactionId});

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String? _selectedCategoryId;
  DateTime _date = DateTime.now();
  bool _loading = false;
  bool _initialized = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _initFromExisting(List<TransactionModel> transactions) {
    if (_initialized || widget.transactionId == null) return;
    final tx = transactions.firstWhere(
      (t) => t.id == widget.transactionId,
      orElse: () => throw Exception('No encontrado'),
    );
    _amountCtrl.text = tx.amount.toStringAsFixed(0);
    _notesCtrl.text = tx.notes;
    _selectedCategoryId = tx.categoryId;
    _date = tx.date;
    _initialized = true;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una categoría')),
      );
      return;
    }

    setState(() => _loading = true);
    final uid = ref.read(authStateProvider).valueOrNull!.uid;
    final repo = ref.read(transactionRepositoryProvider(uid));

    try {
      final tx = TransactionModel(
        id: widget.transactionId ?? const Uuid().v4(),
        categoryId: _selectedCategoryId!,
        amount: double.parse(_amountCtrl.text.replaceAll('.', '').replaceAll(',', '.')),
        date: _date,
        notes: _notesCtrl.text.trim(),
      );

      if (widget.transactionId != null) {
        await repo.update(tx);
      } else {
        await repo.add(tx);
      }

      if (mounted) context.go('/transactions');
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

    final catAsync = ref.watch(categoriesProvider(uid));
    final txAsync = ref.watch(transactionsProvider(uid));

    // Pre-fill when editing
    txAsync.whenData((txs) => _initFromExisting(txs));

    final isEdit = widget.transactionId != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Editar gasto' : 'Nuevo gasto')),
      body: catAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (cats) => Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Amount
              TextFormField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Monto',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Ingresa el monto';
                  final parsed = double.tryParse(v.replaceAll('.', '').replaceAll(',', '.'));
                  if (parsed == null || parsed <= 0) return 'Monto inválido';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Category
              DropdownButtonFormField<String>(
                key: ValueKey(_selectedCategoryId),
                initialValue: _selectedCategoryId,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  prefixIcon: Icon(Icons.category_outlined),
                  border: OutlineInputBorder(),
                ),
                items: cats
                    .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategoryId = v),
                validator: (v) => v == null ? 'Selecciona una categoría' : null,
              ),
              const SizedBox(height: 16),

              // Date
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_outlined),
                title: const Text('Fecha'),
                subtitle: Text(AppDateUtils.formatDate(_date)),
                trailing: const Icon(Icons.chevron_right),
                shape: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                onTap: _pickDate,
              ),
              const SizedBox(height: 16),

              // Notes
              TextFormField(
                controller: _notesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notas (opcional)',
                  prefixIcon: Icon(Icons.notes_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 32),

              FilledButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(isEdit ? 'Guardar cambios' : 'Registrar gasto'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
