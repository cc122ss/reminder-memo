import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/memo_model.dart';

/// 全平台兼容的数据库服务（SharedPreferences + JSON）
class DatabaseService {
  static const _usersKey = 'db_users_v2';
  static const _memosKey = 'db_memos_v2';
  static const _uidCounter = 'db_uid_ctr';
  static const _midCounter = 'db_mid_ctr';

  // ---- 内部 ----

  static Future<List<Map<String, dynamic>>> _getList(String key) async {
    final s = (await SharedPreferences.getInstance()).getString(key);
    if (s == null) return [];
    return (jsonDecode(s) as List).cast<Map<String, dynamic>>();
  }

  static Future<void> _setList(
    String key,
    List<Map<String, dynamic>> list,
  ) async {
    await (await SharedPreferences.getInstance()).setString(
      key,
      jsonEncode(list),
    );
  }

  static Future<int> _nextId(String key) async {
    final p = await SharedPreferences.getInstance();
    final id = (p.getInt(key) ?? 0) + 1;
    await p.setInt(key, id);
    return id;
  }

  // ---- Users ----

  static Future<UserModel?> register(String email, String password) async {
    final list = await _getList(_usersKey);
    if (list.any((u) => u['email'] == email)) return null;
    final id = await _nextId(_uidCounter);
    final u = {
      'id': id,
      'email': email,
      'password': password,
      'avatar_path': '',
    };
    list.add(u);
    await _setList(_usersKey, list);
    return UserModel.fromMap(u);
  }

  static Future<UserModel?> login(String email, String password) async {
    final list = await _getList(_usersKey);
    for (final u in list) {
      if (u['email'] == email && u['password'] == password)
        return UserModel.fromMap(u);
    }
    return null;
  }

  static Future<UserModel?> getUser(int id) async {
    final list = await _getList(_usersKey);
    for (final u in list) {
      if (u['id'] == id) return UserModel.fromMap(u);
    }
    return null;
  }

  static Future<bool> updateUser(UserModel user) async {
    final list = await _getList(_usersKey);
    final i = list.indexWhere((u) => u['id'] == user.id);
    if (i == -1) return false;
    list[i] = user.toMap();
    await _setList(_usersKey, list);
    return true;
  }

  static Future<bool> changePassword(int userId, String newPassword) async {
    final list = await _getList(_usersKey);
    final i = list.indexWhere((u) => u['id'] == userId);
    if (i == -1) return false;
    list[i]['password'] = newPassword;
    await _setList(_usersKey, list);
    return true;
  }

  // ---- Memos ----

  static Future<List<MemoModel>> getMemos(int userId) async {
    final list = await _getList(_memosKey);
    return list
        .where((m) => m['user_id'] == userId)
        .map((m) => MemoModel.fromMap(m))
        .toList()
      ..sort((a, b) => a.reminderTime.compareTo(b.reminderTime));
  }

  static Future<List<MemoModel>> getUpcomingMemos(int userId) async {
    final now = DateTime.now().toIso8601String();
    final list = await _getList(_memosKey);
    return list
        .where(
          (m) =>
              m['user_id'] == userId &&
              m['is_time_triggered'] == 0 &&
              (m['reminder_time'] as String).compareTo(now) > 0,
        )
        .map((m) => MemoModel.fromMap(m))
        .toList()
      ..sort((a, b) => a.reminderTime.compareTo(b.reminderTime));
  }

  static Future<List<MemoModel>> getLocationPendingMemos(int userId) async {
    final list = await _getList(_memosKey);
    return list
        .where(
          (m) =>
              m['user_id'] == userId &&
              m['is_location_triggered'] == 0 &&
              (m['location'] as String?)?.isNotEmpty == true,
        )
        .map((m) => MemoModel.fromMap(m))
        .toList();
  }

  static Future<List<MemoModel>> getMemosInRange(
    int userId,
    DateTime start,
    DateTime end,
  ) async {
    final s = start.toIso8601String();
    final e = end.toIso8601String();
    final list = await _getList(_memosKey);
    return list
        .where((m) {
          final ct = m['created_at'] as String?;
          if (ct == null) return false;
          return m['user_id'] == userId &&
              ct.compareTo(s) >= 0 &&
              ct.compareTo(e) <= 0;
        })
        .map((m) => MemoModel.fromMap(m))
        .toList();
  }

  static Future<int> insertMemo(MemoModel m) async {
    final list = await _getList(_memosKey);
    final id = await _nextId(_midCounter);
    final map = m.toMap();
    map['memo_id'] = id;
    list.add(map);
    await _setList(_memosKey, list);
    return id;
  }

  static Future<int> updateMemo(MemoModel m) async {
    final list = await _getList(_memosKey);
    final i = list.indexWhere((x) => x['memo_id'] == m.memoId);
    if (i == -1) return 0;
    final map = m.toMap();
    map['memo_id'] = m.memoId;
    list[i] = map;
    await _setList(_memosKey, list);
    return 1;
  }

  static Future<int> deleteMemo(int id) async {
    final list = await _getList(_memosKey);
    list.removeWhere((x) => x['memo_id'] == id);
    await _setList(_memosKey, list);
    return 1;
  }

  static Future<void> markTimeTriggered(int id) async {
    final list = await _getList(_memosKey);
    final i = list.indexWhere((x) => x['memo_id'] == id);
    if (i != -1) {
      list[i]['is_time_triggered'] = 1;
      await _setList(_memosKey, list);
    }
  }

  static Future<void> markLocationTriggered(int id) async {
    final list = await _getList(_memosKey);
    final i = list.indexWhere((x) => x['memo_id'] == id);
    if (i != -1) {
      list[i]['is_location_triggered'] = 1;
      await _setList(_memosKey, list);
    }
  }
}
