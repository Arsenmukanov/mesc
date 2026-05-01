import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/subject.dart';
import '../utils/constants.dart';

/// Persists recent mistake strings per subject for adaptive practice.
class MistakeStorageService {
  MistakeStorageService(this._prefs);

  final SharedPreferences _prefs;

  static String _key(String subjectId) => 'mistakes_$subjectId';

  Future<List<String>> loadMistakes(String subjectId) async {
    final raw = _prefs.getString(_key(subjectId));
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw);
    if (list is! List) return [];
    return list.map((e) => '$e').where((s) => s.trim().isNotEmpty).toList();
  }

  /// Keeps the latest [maxItems] entries (FIFO trim from the front).
  Future<void> appendMistake(String subjectId, String mistake, {int maxItems = 24}) async {
    final current = await loadMistakes(subjectId);
    current.add(mistake.trim());
    while (current.length > maxItems) {
      current.removeAt(0);
    }
    await _prefs.setString(_key(subjectId), jsonEncode(current));
  }

  Future<void> clear(String subjectId) async {
    await _prefs.remove(_key(subjectId));
  }

  /// One recent mistake line per subject (for home “Weak topics”).
  Future<List<(Subject subject, String line)>> recentMistakePerSubject({
    int maxSubjects = 8,
  }) async {
    final out = <(Subject, String)>[];
    for (final s in kSubjects) {
      final list = await loadMistakes(s.id);
      if (list.isEmpty) continue;
      out.add((s, list.last));
      if (out.length >= maxSubjects) break;
    }
    return out;
  }
}
