import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/subject.dart';
import '../utils/constants.dart';

/// Saved primary STEM focus driving recommendations & home priority.
class MainSubjectNotifier extends ChangeNotifier {
  MainSubjectNotifier(this._prefs) {
    _load();
  }

  final SharedPreferences _prefs;
  String? _focusId;

  void _load() {
    final raw = _prefs.getString(kPrefsMainSubjectFocus);
    if (raw != null && kMainSubjectPickIds.contains(raw)) {
      _focusId = raw;
    } else {
      _focusId = null;
    }
  }

  bool get hasFocus => _focusId != null;

  String? get focusId => _focusId;

  Subject get stemSubject => subjectById(_focusId!)!;
  Future<void> setFocusSubject(String id) async {
    if (!kMainSubjectPickIds.contains(id)) return;
    await _prefs.setString(kPrefsMainSubjectFocus, id);
    _focusId = id;
    notifyListeners();
  }

  Future<void> clearFocus() async {
    await _prefs.remove(kPrefsMainSubjectFocus);
    _focusId = null;
    notifyListeners();
  }
}
