import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;
  ThemeMode get mode => _mode;

  ThemeProvider() { _load(); }

  Future<void> _load() async {
    final v = (await SharedPreferences.getInstance()).getString('theme_mode') ?? 'system';
    _mode = v == 'light' ? ThemeMode.light : v == 'dark' ? ThemeMode.dark : ThemeMode.system;
    notifyListeners();
  }

  Future<void> setMode(ThemeMode m) async {
    _mode = m;
    notifyListeners();
    final s = m == ThemeMode.light ? 'light' : m == ThemeMode.dark ? 'dark' : 'system';
    await (await SharedPreferences.getInstance()).setString('theme_mode', s);
  }
}
