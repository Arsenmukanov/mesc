import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(SharedPreferences prefs) : _service = AuthService(prefs) {
    _email = _service.currentEmail;
  }

  final AuthService _service;

  String? _email;

  bool get isSignedIn => _email != null && _email!.isNotEmpty;
  String? get email => _email;

  Future<void> login(String email, String password) async {
    await _service.login(email, password);
    _email = _service.currentEmail;
    notifyListeners();
  }

  Future<void> register(String email, String password) async {
    await _service.register(email, password);
    _email = _service.currentEmail;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _service.signOut();
    _email = null;
    notifyListeners();
  }
}
