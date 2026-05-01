import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../utils/constants.dart';

/// Minimal email/password auth persisted locally (demo only).
class AuthService {
  AuthService(this._prefs);

  final SharedPreferences _prefs;

  String? get currentEmail => _prefs.getString(kPrefsSessionEmail);

  Future<void> signOut() async {
    await _prefs.remove(kPrefsSessionEmail);
  }

  Future<void> register(String email, String password) async {
    final map = await _loadUsers();
    final key = email.trim().toLowerCase();
    if (map.containsKey(key)) {
      throw StateError('That email is already registered.');
    }
    map[key] = password;
    await _saveUsers(map);
    await _prefs.setString(kPrefsSessionEmail, key);
  }

  Future<void> login(String email, String password) async {
    final map = await _loadUsers();
    final key = email.trim().toLowerCase();
    final stored = map[key];
    if (stored == null || stored != password) {
      throw StateError('Invalid email or password.');
    }
    await _prefs.setString(kPrefsSessionEmail, key);
  }

  Future<Map<String, String>> _loadUsers() async {
    final raw = _prefs.getString(kPrefsUsersMap);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return {};
    return decoded.map((k, v) => MapEntry('$k', '$v'));
  }

  Future<void> _saveUsers(Map<String, String> map) async {
    await _prefs.setString(kPrefsUsersMap, jsonEncode(map));
  }
}
