import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/constants.dart';

/// Tracks last opened subject so Home “Continue learning” stays fresh.
class SessionHintsNotifier extends ChangeNotifier {
  SessionHintsNotifier(this._prefs);

  final SharedPreferences _prefs;

  String? get lastOpenedSubjectId => _prefs.getString(kPrefsLastOpenedSubject);

  Future<void> setLastOpenedSubject(String subjectId) async {
    await _prefs.setString(kPrefsLastOpenedSubject, subjectId);
    notifyListeners();
  }
}
