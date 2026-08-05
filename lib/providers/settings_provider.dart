import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider with ChangeNotifier {
  bool _notificationsOn = true;
  bool _locationOn = true;
  bool get notificationsOn => _notificationsOn;
  bool get locationOn => _locationOn;

  SettingsProvider() { _load(); }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    _notificationsOn = p.getBool('notifications_on') ?? true;
    _locationOn = p.getBool('location_on') ?? true;
    notifyListeners();
  }

  Future<void> setNotifications(bool v) async {
    _notificationsOn = v; notifyListeners();
    (await SharedPreferences.getInstance()).setBool('notifications_on', v);
  }

  Future<void> setLocation(bool v) async {
    _locationOn = v; notifyListeners();
    (await SharedPreferences.getInstance()).setBool('location_on', v);
  }
}
