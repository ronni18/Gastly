import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/app_date_utils.dart';
import '../../models/category_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/local_settings_provider.dart';
import '../../providers/transaction_provider.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    if (user == null) return const SizedBox.shrink();

    final uid = user.uid;
    final period = ref.watch(selectedPeriodProvider);
    final mode = ref.watch(reportModeProvider);
    final cutoffDay = ref.watch(cutoffDayProvider);
    final txAsync = ref.watch(transactionsProvider(uid));
    final catAsync = ref.watch(categoriesProvider(uid));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes'),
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
      body: txAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (allTx) {
          final cats = catAsync.valueOrNull ?? [];
          final catMap = {for (final c in cats) c.id: c};
          final periodTx = allTx.where((t) => period.contains(t.date)).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ── Selector de modo ──────────────────────────────────────
              _PeriodModeBar(mode: mode, cutoffDay: cutoffDay),
              const SizedBox(height: 12),

              if (periodTx.isEmpty) ...[
                const SizedBox(height: 48),
                const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bar_chart_outlined, size: 48),
                      SizedBox(height: 12),
                      Text('Sin datos para este periodo'),
                    ],
                  ),
                ),
              ] else ...[
                _buildContent(context, periodTx, allTx, catMap, period),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List periodTx,
    List allTx,
    Map catMap,
    BillingPeriod period,
  ) {
    final total = periodTx.fold(0.0, (s, t) => s + t.amount);
    final dailyAvg = total / period.daysInPeriod;

    final fixedTotal = periodTx
        .where((t) => catMap[t.categoryId]?.type == CategoryType.fixed)
        .fold(0.0, (s, t) => s + t.amount);
    final variableTotal = total - fixedTotal;

    final frequency = _computeFrequency(
      allTx.where((t) => !t.date.isAfter(period.end)).toList(),
    );

    final byCategory = <String, double>{};
    for (final t in periodTx) {
      byCategory[t.categoryId] = (byCategory[t.categoryId] ?? 0) + t.amount;
    }
    final sortedCats = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, 'Resumen del periodo'),
        const SizedBox(height: 8),
        _infoTile(context, 'Total del periodo',
            AppDateUtils.formatCurrency(total), Icons.payments_outlined),
        _infoTile(context, 'Promedio diario',
            AppDateUtils.formatCurrency(dailyAvg), Icons.today_outlined),
        _infoTile(context, 'Gastos fijos',
            AppDateUtils.formatCurrency(fixedTotal), Icons.repeat),
        _infoTile(context, 'Gastos variables',
            AppDateUtils.formatCurrency(variableTotal),
            Icons.shopping_cart_outlined),
        _infoTile(context, 'Transacciones', '${periodTx.length}',
            Icons.receipt_long_outlined),
        const SizedBox(height: 24),
        _sectionTitle(context, 'Distribución por categoría'),
        const SizedBox(height: 8),
        ...sortedCats.map((e) {
          final cat = catMap[e.key];
          final pct = total > 0 ? e.value / total : 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(cat?.name ?? '?'),
                    Text(
                      '${(pct * 100).toStringAsFixed(1)}%  ${AppDateUtils.formatCurrency(e.value)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 8,
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 24),
        _sectionTitle(context, 'Frecuencia de compras (promedio días)'),
        const SizedBox(height: 8),
        if (frequency.isEmpty)
          const Text('Necesitas más registros para calcular frecuencia.')
        else
          ...frequency.entries.map((e) {
            final cat = catMap[e.key];
            return _infoTile(
              context,
              cat?.name ?? '?',
              'cada ${e.value.toStringAsFixed(1)} días',
              Icons.schedule_outlined,
            );
          }),
      ],
    );
  }

  Widget _sectionTitle(BuildContext context, String text) => Text(
        text,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.bold),
      );

  Widget _infoTile(
      BuildContext context, String label, String value, IconData icon) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: cs.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Map<String, double> _computeFrequency(List txs) {
    final datesByCategory = <String, List<DateTime>>{};
    for (final t in txs) {
      datesByCategory.putIfAbsent(t.categoryId, () => []).add(t.date);
    }
    final result = <String, double>{};
    for (final entry in datesByCategory.entries) {
      final dates = entry.value..sort();
      if (dates.length < 2) continue;
      double totalDays = 0;
      for (int i = 1; i < dates.length; i++) {
        totalDays += dates[i].difference(dates[i - 1]).inDays;
      }
      result[entry.key] = totalDays / (dates.length - 1);
    }
    return result;
  }
}

class _PeriodModeBar extends ConsumerWidget {
  final ReportMode mode;
  final int cutoffDay;

  const _PeriodModeBar({required this.mode, required this.cutoffDay});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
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
    );
  }
}
