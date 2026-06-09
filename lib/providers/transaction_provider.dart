import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/utils/app_date_utils.dart';
import '../models/transaction_model.dart';
import '../repositories/transaction_repository.dart';
import 'category_provider.dart';
import 'local_settings_provider.dart';

final transactionRepositoryProvider =
    Provider.family<TransactionRepository, String>(
  (ref, uid) =>
      TransactionRepository(ref.watch(firestoreServiceProvider), uid),
);

final transactionsProvider =
    StreamProvider.family<List<TransactionModel>, String>(
  (ref, uid) => ref.watch(transactionRepositoryProvider(uid)).watch(),
);

final selectedMonthProvider = StateProvider<DateTime>((_) => DateTime.now());

/// Periodo activo según el modo y el mes de referencia seleccionado.
final selectedPeriodProvider = Provider<BillingPeriod>((ref) {
  final mode = ref.watch(reportModeProvider);
  final cutoff = ref.watch(cutoffDayProvider);
  final refDate = ref.watch(selectedMonthProvider);
  return mode == ReportMode.monthly
      ? BillingPeriod.forCalendarMonth(refDate)
      : BillingPeriod.forCutoffDay(refDate, cutoff);
});
