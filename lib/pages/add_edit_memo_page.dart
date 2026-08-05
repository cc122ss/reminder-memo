import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/memo_model.dart';
import '../services/nlp_service.dart';
import '../services/sentiment_service.dart';

class AddEditMemoPage extends StatefulWidget {
  final int userId;
  final MemoModel? existingMemo;
  const AddEditMemoPage({super.key, required this.userId, this.existingMemo});

  @override
  State<AddEditMemoPage> createState() => _AddEditMemoPageState();
}

class _AddEditMemoPageState extends State<AddEditMemoPage> {
  final _textCtrl = TextEditingController();
  late DateTime _time;
  String _loc = '', _title = '';
  late int _sentiment;
  bool _parsed = false;

  bool get _editing => widget.existingMemo != null;

  @override
  void initState() {
    super.initState();
    if (_editing) {
      final m = widget.existingMemo!;
      _textCtrl.text = m.rawText;
      _time = m.reminderTime;
      _loc = m.location;
      _title = m.title;
      _sentiment = m.sentimentScore;
      _parsed = true;
    } else {
      _time = DateTime.now().add(const Duration(hours: 1));
      _sentiment = 0;
    }
  }

  void _parse() {
    final r = NlpService.parse(_textCtrl.text.trim());
    if (r.title.isEmpty) return;
    setState(() {
      _title = r.title;
      _time = r.time;
      _loc = r.location;
      _sentiment = SentimentService.analyze(_textCtrl.text.trim());
      _parsed = true;
    });
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _time,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null)
      setState(
        () =>
            _time = DateTime(d.year, d.month, d.day, _time.hour, _time.minute),
      );
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_time),
    );
    if (t != null)
      setState(
        () => _time = DateTime(
          _time.year,
          _time.month,
          _time.day,
          t.hour,
          t.minute,
        ),
      );
  }

  void _save() {
    if (_title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('请输入内容'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }
    final m = MemoModel(
      memoId: widget.existingMemo?.memoId,
      userId: widget.userId,
      title: _title,
      reminderTime: _time,
      location: _loc,
      sentimentScore: _sentiment,
      isTimeTriggered: false,
      isLocationTriggered: false,
      rawText: _textCtrl.text.trim(),
      createdAt: widget.existingMemo?.createdAt ?? DateTime.now(),
    );
    Navigator.pop(context, m);
  }

  Color _c(int s) => s > 0
      ? Colors.green
      : s < 0
      ? Colors.redAccent
      : Colors.grey;

  @override
  Widget build(BuildContext c) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? '编辑备忘' : '新建备忘'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('保存', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _textCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: '明天下午3点去超市买菜',
                labelText: '输入自然语言描述',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _parse,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('智能解析'),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (_parsed) ...[
              Text(
                '解析结果',
                style: Theme.of(
                  c,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: TextEditingController(text: _title),
                onChanged: (v) => _title = v,
                decoration: InputDecoration(
                  labelText: '标题',
                  prefixIcon: const Icon(Icons.title),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today),
                      label: Text(DateFormat('yyyy年MM月dd日').format(_time)),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickTime,
                      icon: const Icon(Icons.access_time),
                      label: Text(DateFormat('HH:mm').format(_time)),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: TextEditingController(text: _loc),
                onChanged: (v) => _loc = v,
                decoration: InputDecoration(
                  labelText: '地点',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _c(_sentiment).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Text(
                      SentimentService.emoji(_sentiment),
                      style: const TextStyle(fontSize: 28),
                    ),
                    const SizedBox(width: 12),
                    const Text('情感分析: '),
                    Text(
                      _sentiment > 0
                          ? '正向'
                          : _sentiment < 0
                          ? '负向'
                          : '中性',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _c(_sentiment),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }
}
