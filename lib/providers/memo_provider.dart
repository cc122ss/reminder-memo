import 'package:flutter/material.dart';
import '../models/memo_model.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../services/location_service.dart';

class MemoProvider with ChangeNotifier {
  List<MemoModel> _all = [], _upcoming = [];
  List<MemoModel> get all => _all;
  List<MemoModel> get upcoming => _upcoming;
  bool _loading = false;
  bool get loading => _loading;
  bool _locActive = false;

  String countdown(int userId) {
    final now = DateTime.now();
    final list = _all
        .where((m) => !m.isTimeTriggered && m.reminderTime.isAfter(now))
        .toList();
    if (list.isEmpty) return '暂无即将提醒';
    list.sort((a, b) => a.reminderTime.compareTo(b.reminderTime));
    final d = list.first.reminderTime.difference(now);
    if (d.isNegative) return '已过期';
    if (d.inDays > 0)
      return '${d.inDays}天${d.inHours % 24}小时${d.inMinutes % 60}分钟';
    if (d.inHours > 0) return '${d.inHours}小时${d.inMinutes % 60}分钟';
    return '${d.inMinutes}分钟';
  }

  Future<void> loadAll(int userId) async {
    _loading = true;
    notifyListeners();
    _all = await DatabaseService.getMemos(userId);
    _loading = false;
    notifyListeners();
  }

  Future<void> loadUpcoming(int userId) async {
    _upcoming = await DatabaseService.getUpcomingMemos(userId);
    notifyListeners();
  }

  Future<void> add(MemoModel m, bool notifyEnabled) async {
    final id = await DatabaseService.insertMemo(m);
    final saved = m.copyWith(memoId: id);
    if (notifyEnabled && saved.reminderTime.isAfter(DateTime.now())) {
      await NotificationService.schedule(
        id: id,
        title: saved.title,
        body: saved.location.isNotEmpty ? '地点:${saved.location}' : '',
        time: saved.reminderTime,
      );
    }
    _all.add(saved);
    _all.sort((a, b) => a.reminderTime.compareTo(b.reminderTime));
    notifyListeners();
  }

  Future<void> update(MemoModel m, bool notifyEnabled) async {
    await DatabaseService.updateMemo(m);
    await NotificationService.cancel(m.memoId!);
    if (notifyEnabled && m.reminderTime.isAfter(DateTime.now())) {
      await NotificationService.schedule(
        id: m.memoId!,
        title: m.title,
        body: m.location.isNotEmpty ? '地点:${m.location}' : '',
        time: m.reminderTime,
      );
    }
    final i = _all.indexWhere((x) => x.memoId == m.memoId);
    if (i != -1) _all[i] = m;
    _all.sort((a, b) => a.reminderTime.compareTo(b.reminderTime));
    notifyListeners();
  }

  Future<void> delete(int id) async {
    await DatabaseService.deleteMemo(id);
    await NotificationService.cancel(id);
    _all.removeWhere((x) => x.memoId == id);
    _upcoming.removeWhere((x) => x.memoId == id);
    notifyListeners();
  }

  Future<void> startLocation(int userId) async {
    if (_locActive) return;
    final ok = await LocationService.requestPermission();
    if (!ok) return;
    _locActive = true;
    LocationService.startPeriodicCheck(
      getPending: () async {
        final list = await DatabaseService.getLocationPendingMemos(userId);
        return list
            .map(
              (m) => {
                'memo_id': m.memoId,
                'title': m.title,
                'location': m.location,
              },
            )
            .toList();
      },
      onMatch: (title, loc, memoId) async {
        await NotificationService.showNow(
          id: memoId ?? DateTime.now().millisecond,
          title: '📍位置提醒',
          body: '$title ($loc)',
        );
      },
      markTriggered: DatabaseService.markLocationTriggered,
    );
  }

  void stopLocation() {
    LocationService.stop();
    _locActive = false;
  }
}
