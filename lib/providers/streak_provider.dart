import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/constants.dart';

/// Серия дней с заходом в приложение (обновляется при открытии [MainShell]).
class StreakNotifier extends ChangeNotifier {
  StreakNotifier(this._prefs) {
    _days = _prefs.getInt(kPrefsStreakCount) ?? 0;
  }

  final SharedPreferences _prefs;

  int _days = 0;
  int get days => _days;

  String _dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Вызывать раз в сессию после входа (например из MainShell).
  void applyDailyRollforward() {
    final today = DateTime.now();
    final todayKey = _dayKey(DateTime(today.year, today.month, today.day));
    final last = _prefs.getString(kPrefsStreakLastDay);

    if (last == todayKey) {
      notifyListeners();
      return;
    }

    final yesterdayKey = _dayKey(today.subtract(const Duration(days: 1)));
    final prevCount = _prefs.getInt(kPrefsStreakCount) ?? 0;

    final int next;
    if (last == null || last.isEmpty) {
      next = 1;
    } else if (last == yesterdayKey) {
      next = prevCount + 1;
    } else {
      next = 1;
    }

    _prefs.setInt(kPrefsStreakCount, next);
    _prefs.setString(kPrefsStreakLastDay, todayKey);
    _days = next;
    notifyListeners();
  }
}
