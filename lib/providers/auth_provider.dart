import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

class AuthProvider with ChangeNotifier {
  UserModel? _user;
  bool _loading = true;
  UserModel? get user => _user;
  bool get loading => _loading;
  bool get loggedIn => _user != null;

  AuthProvider() {
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final id = (await SharedPreferences.getInstance()).getInt('user_id');
    if (id != null) _user = await DatabaseService.getUser(id);
    _loading = false;
    notifyListeners();
  }

  Future<String?> login(String email, String password) async {
    final u = await DatabaseService.login(email.trim(), password.trim());
    if (u == null) return '邮箱或密码错误';
    _user = u;
    await _saveId(u.id!);
    notifyListeners();
    return null;
  }

  Future<String?> register(String email, String password) async {
    if (email.trim().isEmpty || password.trim().isEmpty) return '邮箱和密码不能为空';
    if (password.length < 6) return '密码不能少于6位';
    final u = await DatabaseService.register(email.trim(), password.trim());
    if (u == null) return '该邮箱已被注册';
    _user = u;
    await _saveId(u.id!);
    notifyListeners();
    return null;
  }

  Future<void> refresh() async {
    if (_user != null) _user = await DatabaseService.getUser(_user!.id!);
    notifyListeners();
  }

  Future<bool> changePassword(String oldPw, String newPw) async {
    if (_user == null) return false;
    if (_user!.password != oldPw) return false;
    await DatabaseService.changePassword(_user!.id!, newPw);
    _user = _user!.copyWith(password: newPw);
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _user = null;
    await (await SharedPreferences.getInstance()).remove('user_id');
    notifyListeners();
  }

  Future<void> _saveId(int id) async =>
      (await SharedPreferences.getInstance()).setInt('user_id', id);
}
