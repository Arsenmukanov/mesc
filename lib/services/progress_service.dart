import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/subject_progress.dart';

/// Persists per-subject progress blobs as one JSON map.
class ProgressService {
  ProgressService(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'subject_progress_v2';

  Future<Map<String, SubjectProgress>> loadAll() async {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return {};
    return decoded.map(
      (k, v) => MapEntry(
        '$k',
        SubjectProgress.fromJson(Map<String, dynamic>.from(v as Map)),
      ),
    );
  }

  Future<void> saveAll(Map<String, SubjectProgress> map) async {
    final encoded = jsonEncode(
      map.map((k, v) => MapEntry(k, v.toJson())),
    );
    await _prefs.setString(_key, encoded);
  }
}
