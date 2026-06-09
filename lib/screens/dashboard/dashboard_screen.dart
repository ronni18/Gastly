import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/app_date_utils.dart';
import '../../models/category_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/local_settings_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/expense_card.dart';
import '../../widgets/summary_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    if (user == null) return const SizedBox.shrink();

    final uid = user.uid;

    // Siembra categorías por defecto si el usuario no tiene ninguna.
    ref.watch(userInitProvider(uid));
    final txAsync = ref.watch(transactionsProvider(uid));
    final catAsync = ref.watch(categoriesProvider(uid));
    final mode = ref.watch(reportModeProvider);
    final cutoffDay = ref.watch(cutoffDayProvider);
    final now = DateTime.now();

    // El dashboard siempre muestra el periodo actual, no el navegable.
    final currentPeriod = mode == ReportMode.monthly
        ? BillingPeriod.forCalendarMonth(now)
        : BillingPeriod.forCutoffDay(now, cutoffDay);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gastly'),
        actions: [
          IconButton(
            icon: const Icon(Icons.category_outlined),
            tooltip: 'Categorías',
            onPressed: () => context.go('/categories'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/transactions/add'),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo gasto'),
      ),
      body: txAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (allTx) {
          final cats = catAsync.valueOrNull ?? [];
          final catMap = {for (final c in cats) c.id: c};

          final periodTx =
              allTx.where((t) => currentPeriod.contains(t.date)).toList();

          final total = periodTx.fold(0.0, (s, t) => s + t.amount);

          final byCategory = <String, double>{};
          for (final t in periodTx) {
            byCategory[t.categoryId] =
                (byCategory[t.categoryId] ?? 0) + t.amount;
          }

          String topCatName = '-';
          if (byCategory.isNotEmpty) {
            final topId = byCategory.entries
                .reduce((a, b) => a.value > b.value ? a : b)
                .key;
            topCatName = catMap[topId]?.name ?? '-';
          }

          final recent = allTx.take(5).toList();

          return ListView(
            padding: const EdgeInsets.only(bottom: 80),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  AppDateUtils.formatPeriodLabel(currentPeriod, mode),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 1.4,
                  children: [
                    SummaryCard(
                      title: 'Total del periodo',
                      value: AppDateUtils.formatCurrency(total),
                      icon: Icons.payments_outlined,
                    ),
                    SummaryCard(
                      title: 'Transacciones',
                      value: '${periodTx.length}',
                      icon: Icons.receipt_long_outlined,
                      color: Theme.of(context).colorScheme.secondaryContainer,
                    ),
                    SummaryCard(
                      title: 'Mayor categoría',
                      value: topCatName,
                      icon: Icons.emoji_events_outlined,
                      color: Theme.of(context).colorScheme.tertiaryContainer,
                    ),
                    SummaryCard(
                      title: 'Categorías activas',
                      value: '${byCategory.length}',
                      icon: Icons.category_outlined,
                      color: Theme.of(context).colorScheme.errorContainer,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (byCategory.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Gasto por categoría',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 8),
                ..._buildCategoryBars(context, byCategory, catMap, total),
                const SizedBox(height: 16),
              ],
              if (recent.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Últimos gastos',
                          style: Theme.of(context).textTheme.titleMedium),
                      TextButton(
                        onPressed: () => context.go('/transactions'),
                        child: const Text('Ver todos'),
                      ),
                    ],
                  ),
                ),
                ...recent.map(
                    (t) => ExpenseCard(
                        transaction: t, category: catMap[t.categoryId])),
              ],
              if (allTx.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(Icons.inbox_outlined, size: 64),
                      SizedBox(height: 16),
                      Text(
                          'Aún no hay gastos registrados.\nToca + para añadir uno.',
                          textAlign: TextAlign.center),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildCategoryBars(
    BuildContext context,
    Map<String, double> byCategory,
    Map<String, CategoryModel> catMap,
    double total,
  ) {
    final sorted = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.map((e) {
      final cat = catMap[e.key];
      final pct = total > 0 ? e.value / total : 0.0;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(cat?.name ?? '?',
                    style: Theme.of(context).textTheme.bodyMedium),
                Text(AppDateUtils.formatCurrency(e.value),
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: pct,
                minHeight: 8,
                backgroundColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}
