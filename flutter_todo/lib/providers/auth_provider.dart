import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _api = ApiService();
  String? _token;
  bool _initialized = false;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  String? get token => _token;

  /// True when provider finished loading any saved token from storage.
  bool get initialized => _initialized;

  AuthProvider() {
    _loadSavedToken();
  }

  Future<void> _loadSavedToken() async {
    _token = await _api.getToken();
    _initialized = true;
    notifyListeners();
  }

  Future<Map<String, dynamic>> register(
    String username,
    String password,
  ) async {
    final res = await _api.register(username, password);
    _token = await _api.getToken();
    notifyListeners();
    return res;
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    final res = await _api.login(username, password);
    _token = await _api.getToken();
    notifyListeners();
    return res;
  }

  Future<void> logout() async {
    await _api.logout();
    _token = null;
    notifyListeners();
  }
}
