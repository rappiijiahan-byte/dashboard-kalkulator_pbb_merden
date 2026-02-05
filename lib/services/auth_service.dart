import 'package:flutter/material.dart';

class AuthService extends ChangeNotifier {
  bool _isLoggedIn = false;
  String _currentUser = '';
  String _currentRole = '';

  bool get isLoggedIn => _isLoggedIn;
  String get currentUser => _currentUser;
  String get currentRole => _currentRole;

  // Demo credentials
  final Map<String, Map<String, String>> _users = {
    'admin': {'password': 'admin123', 'role': 'admin', 'name': 'Admin Desa'},
  };

  Future<bool> login(String username, String password) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    if (_users.containsKey(username) && _users[username]!['password'] == password) {
      _isLoggedIn = true;
      _currentUser = _users[username]!['name']!;
      _currentRole = _users[username]!['role']!;
      notifyListeners();
      return true;
    }
    return false;
  }

  void logout() {
    _isLoggedIn = false;
    _currentUser = '';
    _currentRole = '';
    notifyListeners();
  }
}
