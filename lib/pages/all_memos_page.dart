import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/memo_provider.dart';
import '../providers/settings_provider.dart';
import '../services/sentiment_service.dart';
import '../models/memo_model.dart';
import 'add_edit_memo_page.dart';

class AllMemosPage extends StatelessWidget {
  const AllMemosPage({super.key});

  Color _bg(int score) {
    if (score > 0) return Colors.green.shade50;
    if (score < 0) return Colors.red.shade50;
    return Colors.grey.shade100;
  }

  @override
  Widget build(BuildContext c) {
    final auth = c.watch<AuthProvider>();
    final memo = c.watch<MemoProvider>();
    final memos = memo.all;

    return Scaffold(
      appBar: AppBar(
        title: const Text('所有备忘录'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => memo.loadAll(auth.user!.id!),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade400, Colors.blue.shade700],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.timer, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '下一个提醒',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    Text(
                      memo.countdown(auth.user?.id ?? 0),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(child: _buildList(c, auth, memo, memos)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final r = await Navigator.push<MemoModel>(
            c,
            MaterialPageRoute(
              builder: (_) => AddEditMemoPage(userId: auth.user!.id!),
            ),
          );
          if (r != null)
            memo.add(r, c.read<SettingsProvider>().notificationsOn);
        },
        icon: const Icon(Icons.add),
        label: const Text('新建备忘'),
      ),
    );
  }

  Widget _buildList(
    BuildContext c,
    AuthProvider auth,
    MemoProvider memo,
    List<MemoModel> memos,
  ) {
    if (memo.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (memos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text('暂无备忘', style: TextStyle(color: Colors.grey.shade500)),
            Text(
              '点击右下角 + 添加',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () => memo.loadAll(auth.user!.id!),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 80),
        itemCount: memos.length,
        itemBuilder: (_, i) {
          final m = memos[i];
          final past = m.reminderTime.isBefore(DateTime.now());
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            color: past ? Colors.grey.shade100 : _bg(m.sentimentScore),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () async {
                final r = await Navigator.push<MemoModel>(
                  c,
                  MaterialPageRoute(
                    builder: (_) => AddEditMemoPage(
                      userId: auth.user!.id!,
                      existingMemo: m,
                    ),
                  ),
                );
                if (r != null)
                  memo.update(r, c.read<SettingsProvider>().notificationsOn);
              },
              onLongPress: () => _del(c, m),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Text(
                      SentimentService.emoji(m.sentimentScore),
                      style: const TextStyle(fontSize: 26),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              decoration: past
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: past ? Colors.grey : null,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 13,
                                color: past
                                    ? Colors.grey
                                    : Theme.of(c).colorScheme.primary,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                DateFormat(
                                  'MM/dd HH:mm',
                                ).format(m.reminderTime),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: past ? Colors.grey : Colors.black54,
                                ),
                              ),
                              if (m.location.isNotEmpty) ...[
                                const SizedBox(width: 10),
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 13,
                                  color: Colors.teal,
                                ),
                                const SizedBox(width: 2),
                                Expanded(
                                  child: Text(
                                    m.location,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.teal,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _del(BuildContext c, MemoModel m) async {
    final ok = await showDialog<bool>(
      context: c,
      builder: (ctx) => AlertDialog(
        title: const Text('删除'),
        content: Text('删除「${m.title}」？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('删除', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (ok == true) c.read<MemoProvider>().delete(m.memoId!);
  }
}
