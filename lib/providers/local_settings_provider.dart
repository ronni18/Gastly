import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/utils/app_date_utils.dart';

class ReportModeNotifier extends StateNotifier<ReportMode> {
  static const _key = 'report_mode';

  ReportModeNotifier() : super(ReportMode.monthly) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_key) == 'cutoff') state = ReportMode.cutoff;
  }

  Future<void> set(ReportMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }
}

class CutoffDayNotifier extends StateNotifier<int> {
  static const _key = 'cutoff_day';

  CutoffDayNotifier() : super(15) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getInt(_key);
    if (stored != null) state = stored;
  }

  Future<void> set(int day) async {
    state = day;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, day);
  }
}

final reportModeProvider =
    StateNotifierProvider<ReportModeNotifier, ReportMode>(
  (_) => ReportModeNotifier(),
);

final cutoffDayProvider =
    StateNotifierProvider<CutoffDayNotifier, int>(
  (_) => CutoffDayNotifier(),
);
