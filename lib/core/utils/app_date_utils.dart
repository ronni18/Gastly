import 'package:intl/intl.dart';

enum ReportMode { monthly, cutoff }

class BillingPeriod {
  final DateTime start;
  final DateTime end;

  const BillingPeriod({required this.start, required this.end});

  static BillingPeriod forCalendarMonth(DateTime ref) {
    final start = DateTime(ref.year, ref.month, 1);
    final end = DateTime(ref.year, ref.month + 1, 0);
    return BillingPeriod(start: start, end: end);
  }

  static BillingPeriod forCutoffDay(DateTime ref, int cutoffDay) {
    final DateTime start;
    if (ref.day >= cutoffDay) {
      start = DateTime(ref.year, ref.month, cutoffDay);
    } else {
      start = DateTime(ref.year, ref.month - 1, cutoffDay);
    }
    // Un día antes del inicio del siguiente periodo
    final end = DateTime(start.year, start.month + 1, cutoffDay - 1);
    return BillingPeriod(start: start, end: end);
  }

  bool contains(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    return !d.isBefore(s) && !d.isAfter(e);
  }

  /// Fecha de inicio del periodo anterior (para navegar).
  DateTime get prevStart => DateTime(start.year, start.month - 1, start.day);

  /// Fecha de inicio del periodo siguiente (para navegar).
  DateTime get nextStart => DateTime(start.year, start.month + 1, start.day);

  int get daysInPeriod => end.difference(start).inDays + 1;
}

class AppDateUtils {
  static String formatDate(DateTime date) =>
      DateFormat('dd/MM/yyyy').format(date);

  static String formatMonth(DateTime date) =>
      DateFormat('MMMM yyyy', 'es').format(date);

  static String formatCurrency(double amount) => NumberFormat.currency(
        locale: 'es_CO',
        symbol: '\$',
        decimalDigits: 0,
      ).format(amount);

  static bool isSameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  static DateTime firstDayOfMonth(DateTime date) =>
      DateTime(date.year, date.month, 1);

  static DateTime lastDayOfMonth(DateTime date) =>
      DateTime(date.year, date.month + 1, 0);

  static List<String> monthsBetween(DateTime start, DateTime end) {
    final months = <String>[];
    var current = DateTime(start.year, start.month);
    while (!current.isAfter(DateTime(end.year, end.month))) {
      months.add(formatMonth(current));
      current = DateTime(current.year, current.month + 1);
    }
    return months;
  }

  /// Etiqueta para el AppBar según el modo de reporte.
  static String formatPeriodLabel(BillingPeriod period, ReportMode mode) {
    if (mode == ReportMode.monthly) {
      return formatMonth(period.start);
    }
    final startStr = DateFormat('d MMM', 'es').format(period.start);
    final endStr = DateFormat('d MMM yyyy', 'es').format(period.end);
    return '$startStr – $endStr';
  }
}
