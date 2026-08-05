import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/memo_provider.dart';
import '../providers/settings_provider.dart';
import '../services/sentiment_service.dart';
import '../models/memo_model.dart';

class UpcomingPage extends StatefulWidget {
  const UpcomingPage({super.key});
  @override State<UpcomingPage> createState() => _UpcomingPageState();
}

class _UpcomingPageState extends State<UpcomingPage> {
  @override
  void initState() { super.initState(); _load(); }

  void _load() {
    final a = context.read<AuthProvider>();
    if (a.user!=null) context.read<MemoProvider>().loadUpcoming(a.user!.id!);
  }

  Future<void> _quickEditTime(MemoModel m) async {
    final d = await showDatePicker(context: context, initialDate: m.reminderTime, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
    if (d==null) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(m.reminderTime));
    if (t==null) return;
    final nt = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    final updated = m.copyWith(reminderTime: nt);
    context.read<MemoProvider>().update(updated, context.read<SettingsProvider>().notificationsOn);
    _load();
  }

  @override
  Widget build(BuildContext c) {
    final memo = c.watch<MemoProvider>();
    final list = memo.upcoming;
    final settings = c.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('即将触发'), centerTitle: true, actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _load)]),
      body: !settings.locationOn
        ? Column(children: [
            Container(margin: const EdgeInsets.all(12), padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(12)),
              child: Row(children: [const Icon(Icons.info_outline, color: Colors.amber), const SizedBox(width: 8), const Text('位置监听已关闭', style: TextStyle(color: Colors.amber))])),
            Expanded(child: _buildList(c, list)),
          ])
        : _buildList(c, list),
    );
  }

  Widget _buildList(BuildContext c, List<MemoModel> list) {
    if (list.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.event_available, size: 64, color: Colors.grey.shade300), const SizedBox(height: 12), Text('暂无即将触发的备忘', style: TextStyle(color: Colors.grey.shade500))]));
    return RefreshIndicator(onRefresh: () async => _load(), child: ListView.builder(
      padding: const EdgeInsets.fromLTRB(12,8,12,80),
      itemCount: list.length,
      itemBuilder: (_, i) {
        final m = list[i];
        final diff = m.reminderTime.difference(DateTime.now());
        final urgent = diff.inHours < 1;
        final cd = diff.inHours > 0 ? '${diff.inHours}小时${diff.inMinutes%60}分钟' : '${diff.inMinutes}分钟';

        return Card(margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14),
            side: urgent ? const BorderSide(color: Colors.orange, width: 2) : BorderSide.none),
          color: urgent ? Colors.orange.shade50 : null,
          child: InkWell(borderRadius: BorderRadius.circular(14),
            onTap: () => _quickEditTime(m),
            onLongPress: () async {
              final ok = await showDialog<bool>(context: c, builder: (ctx)=>AlertDialog(title: const Text('删除'), content: Text('删除「${m.title}」？'),
                actions: [TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('取消')), TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('删除', style:TextStyle(color:Colors.redAccent)))]));
              if (ok==true) { c.read<MemoProvider>().delete(m.memoId!); _load(); }
            },
            child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [
              Text(SentimentService.emoji(m.sentimentScore), style: const TextStyle(fontSize: 26)),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(m.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 4),
                Text(DateFormat('MM/dd HH:mm').format(m.reminderTime), style: const TextStyle(fontSize: 12, color: Colors.black54)),
              ])),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: urgent ? Colors.orange : Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
                child: Text('还剩 $cd', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: urgent ? Colors.orange.shade800 : Colors.blue.shade700))),
            ]))));
      }));
  }
}
