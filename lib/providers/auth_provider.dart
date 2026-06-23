import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/database_helper.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  final DatabaseHelper _dbHelper = DatabaseHelper();

  User? get user => _user;
  bool get isLoggedIn => _user != null;

  Future<bool> login(String username, String password) async {
    User? user = await _dbHelper.loginUser(username, password);
    if (user != null) {
      _user = user;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> register(String username, String password) async {
    User newUser = User(username: username, password: password);
    int result = await _dbHelper.registerUser(newUser);
    return result != -1;
  }

  void logout() {
    _user = null;
    notifyListeners();
  }
}
