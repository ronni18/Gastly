import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/app_date_utils.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/local_settings_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/expense_card.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  String? _selectedCategoryId;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    if (user == null) return const SizedBox.shrink();

    final uid = user.uid;
    final txAsync = ref.watch(transactionsProvider(uid));
    final catAsync = ref.watch(categoriesProvider(uid));
    final period = ref.watch(selectedPeriodProvider);
    final mode = ref.watch(reportModeProvider);
    final cutoffDay = ref.watch(cutoffDayProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gastos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () =>
                ref.read(selectedMonthProvider.notifier).state = period.prevStart,
          ),
          TextButton(
            onPressed: () =>
                ref.read(selectedMonthProvider.notifier).state = DateTime.now(),
            child: Text(
              AppDateUtils.formatPeriodLabel(period, mode),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () =>
                ref.read(selectedMonthProvider.notifier).state = period.nextStart,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/transactions/add'),
        child: const Icon(Icons.add),
      ),
      body: catAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (cats) => txAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (allTx) {
            final catMap = {for (final c in cats) c.id: c};
            var filtered = allTx.where((t) => period.contains(t.date)).toList();
            if (_selectedCategoryId != null) {
              filtered = filtered
                  .where((t) => t.categoryId == _selectedCategoryId)
                  .toList();
            }
            final total = filtered.fold(0.0, (s, t) => s + t.amount);

            return Column(
              children: [
                // ── Selector de modo ──────────────────────────────────────
                _PeriodModeBar(mode: mode, cutoffDay: cutoffDay),
                // ── Chips de categoría ────────────────────────────────────
                if (cats.isNotEmpty)
                  SizedBox(
                    height: 48,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      children: [
                        FilterChip(
                          label: const Text('Todas'),
                          selected: _selectedCategoryId == null,
                          onSelected: (_) =>
                              setState(() => _selectedCategoryId = null),
                        ),
                        const SizedBox(width: 8),
                        ...cats.map(
                          (c) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(c.name),
                              selected: _selectedCategoryId == c.id,
                              onSelected: (_) => setState(() =>
                                  _selectedCategoryId =
                                      _selectedCategoryId == c.id
                                          ? null
                                          : c.id),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                // ── Barra de total ────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${filtered.length} transacciones',
                          style: Theme.of(context).textTheme.bodySmall),
                      Text(
                        AppDateUtils.formatCurrency(total),
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.receipt_long_outlined, size: 48),
                              SizedBox(height: 12),
                              Text('Sin gastos en este periodo'),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding:
                              const EdgeInsets.only(bottom: 80, top: 8),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) {
                            final tx = filtered[i];
                            return ExpenseCard(
                              transaction: tx,
                              category: catMap[tx.categoryId],
                              onEdit: () =>
                                  context.go('/transactions/edit/${tx.id}'),
                              onDelete: () =>
                                  _confirmDelete(context, uid, tx.id),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, String uid, String txId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar gasto'),
        content: const Text('¿Seguro que quieres eliminar este gasto?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref.read(transactionRepositoryProvider(uid)).delete(txId);
    }
  }
}

class _PeriodModeBar extends ConsumerWidget {
  final ReportMode mode;
  final int cutoffDay;

  const _PeriodModeBar({required this.mode, required this.cutoffDay});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SegmentedButton<ReportMode>(
            showSelectedIcon: false,
            style: const ButtonStyle(
                visualDensity: VisualDensity(horizontal: -2, vertical: -2)),
            segments: const [
              ButtonSegment(
                  value: ReportMode.monthly, label: Text('Mes a mes')),
              ButtonSegment(
                  value: ReportMode.cutoff, label: Text('Por corte')),
            ],
            selected: {mode},
            onSelectionChanged: (s) =>
                ref.read(reportModeProvider.notifier).set(s.first),
          ),
          if (mode == ReportMode.cutoff)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Text('Día de corte:',
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(width: 8),
                  DropdownButton<int>(
                    value: cutoffDay,
                    isDense: true,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (int d = 1; d <= 28; d++)
                        DropdownMenuItem(value: d, child: Text('$d')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        ref.read(cutoffDayProvider.notifier).set(val);
                      }
                    },
                  ),
                  Text(' de cada mes',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
